(() => {
    'use strict';

    const root = document.getElementById('dashboard-results');
    if (!root) return;

    const endpoint = root.dataset.dashboardUrl || '/api/bibliotecario/reportes/dashboard';
    const circulacionEndpoint = root.dataset.circulacionUrl || '/api/bibliotecario/reportes/dashboard/circulacion';
    const healthEndpoint = root.dataset.healthUrl || '/actuator/health';
    const poolMetricsEndpoint = root.dataset.poolUrl || '/actuator/metrics';

    const searchForm = document.getElementById('dashboard-search-form');
    const searchInput = document.getElementById('dashboard-search');
    const items = [...document.querySelectorAll('[data-dashboard-item]')];
    const empty = document.getElementById('dashboard-empty');
    const message = document.getElementById('dashboard-message');
    const errorBox = document.getElementById('dashboard-error');
    const errorText = document.getElementById('dashboard-error-text');
    const errorRetryBtn = document.getElementById('dashboard-retry');
    const refreshBtn = document.getElementById('report-refresh');
    const periodSelect = document.getElementById('period-filter');
    const periodRetryBtn = document.getElementById('period-retry');
    const statusModeLoansBtn = document.getElementById('status-mode-loans');
    const statusModeReservationsBtn = document.getElementById('status-mode-reservations');

    const number = new Intl.NumberFormat('es-PE');
    const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    const charts = new Map();
    let statusMode = 'prestamos';
    let latestStatusData = { prestamos: [], reservas: [] };

    const barValueLabelsPlugin = {
        id: 'barValueLabels',
        afterDatasetsDraw(chart) {
            if (!chart.options?.plugins?.barValueLabels?.enabled) return;
            const { ctx } = chart;
            const meta = chart.getDatasetMeta(0);
            if (!meta || !meta.data) return;
            const tokens = getThemeTokens();
            ctx.save();
            ctx.font = `600 12px ${tokens.fontSans}`;
            ctx.fillStyle = tokens.inkPrimary;
            ctx.textBaseline = 'middle';
            ctx.textAlign = 'left';
            meta.data.forEach((bar, index) => {
                const value = chart.data.datasets[0]?.data?.[index];
                if (value == null) return;
                ctx.fillText(number.format(value), bar.x + 8, bar.y);
            });
            ctx.restore();
        }
    };

    const normalizar = text => String(text || '')
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLocaleLowerCase('es-PE');

    function readToken(name, fallback = '') {
        const val = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
        return val || fallback;
    }

    function getThemeTokens() {
        return {
            fontSans: readToken('--font-sans'),
            inkPrimary: readToken('--ink-primary'),
            inkSecondary: readToken('--ink-secondary'),
            inkSlate: readToken('--ink-slate'),
            surfaceCard: readToken('--surface-card'),
            borderHairline: readToken('--border-hairline'),
            primary: readToken('--chart-series-primary'),
            secondary: readToken('--chart-series-secondary'),
            tertiary: readToken('--chart-series-tertiary'),
            quaternary: readToken('--chart-series-quaternary'),
            muted: readToken('--chart-series-muted'),
            areaPrimary: readToken('--chart-area-primary'),
            areaSecondary: readToken('--chart-area-secondary'),
            gridLine: readToken('--chart-grid-line'),
            statusWarningInk: readToken('--status-warning-ink'),
            statusDangerInk: readToken('--status-danger-ink')
        };
    }

    function baseChartOptions(tokens) {
        return {
            responsive: true,
            maintainAspectRatio: false,
            animation: { duration: reducedMotion ? 0 : 500 },
            plugins: {
                legend: {
                    labels: {
                        color: tokens.inkSecondary,
                        font: { family: tokens.fontSans, size: 12, weight: '500' },
                        usePointStyle: true,
                        boxWidth: 8,
                        boxHeight: 8
                    }
                },
                tooltip: {
                    backgroundColor: tokens.inkPrimary,
                    titleColor: tokens.surfaceCard,
                    bodyColor: tokens.surfaceCard,
                    borderColor: tokens.primary,
                    borderWidth: 1,
                    padding: 10,
                    cornerRadius: 8,
                    titleFont: { family: tokens.fontSans, size: 12, weight: '600' },
                    bodyFont: { family: tokens.fontSans, size: 12 }
                }
            }
        };
    }

    function destroyChart(id) {
        const existing = charts.get(id);
        if (existing) {
            existing.destroy();
            charts.delete(id);
        }
    }

    function setMetric(id, value) {
        const el = document.getElementById(id);
        if (el) el.textContent = number.format(value || 0);
    }

    function formatVariation(actual, anterior, pct) {
        if (!anterior || anterior <= 0) {
            if (actual > 0) return { text: 'Nuevo', cls: 'ed-chart-variation ed-chart-variation--up' };
            return { text: '—', cls: 'ed-chart-variation' };
        }
        const value = Number.isFinite(pct) ? pct : ((actual - anterior) / anterior) * 100;
        const rounded = Math.round(value * 10) / 10;
        if (rounded > 0) return { text: `+${rounded}% vs. periodo ant.`, cls: 'ed-chart-variation ed-chart-variation--up' };
        if (rounded < 0) return { text: `${rounded}% vs. periodo ant.`, cls: 'ed-chart-variation ed-chart-variation--down' };
        return { text: '0% vs. periodo ant.', cls: 'ed-chart-variation' };
    }

    function populateAccessibleTable(tableId, headers, rows) {
        const table = document.getElementById(tableId);
        if (!table) return;
        const thead = table.querySelector('thead');
        const tbody = table.querySelector('tbody');
        thead.replaceChildren();
        tbody.replaceChildren();

        const htr = document.createElement('tr');
        headers.forEach(h => {
            const th = document.createElement('th');
            th.scope = 'col';
            th.textContent = h;
            htr.append(th);
        });
        thead.append(htr);

        rows.forEach(cols => {
            const tr = document.createElement('tr');
            cols.forEach(val => {
                const td = document.createElement('td');
                td.textContent = String(val);
                tr.append(td);
            });
            tbody.append(tr);
        });
    }

    function toggleChartState(prefix, state) {
        const skeleton = document.getElementById(`${prefix}-skeleton`);
        const wrap = document.getElementById(`${prefix}-wrap`);
        const emptyEl = document.getElementById(`${prefix}-empty`);
        const errorEl = document.getElementById(`${prefix}-error`);
        if (skeleton) skeleton.hidden = state !== 'loading';
        if (wrap) wrap.hidden = state !== 'ready';
        if (emptyEl) emptyEl.hidden = state !== 'empty';
        if (errorEl) errorEl.hidden = state !== 'error';
    }

    function renderCirculationChart(circulacion) {
        const canvasId = 'monthly-chart';
        destroyChart(canvasId);

        const puntos = (circulacion && circulacion.puntos) || [];
        const totalPrestamos = circulacion?.totalPrestamos || 0;
        const totalDevoluciones = circulacion?.totalDevoluciones || 0;
        const totalPrev = circulacion?.totalPrestamosAnterior || 0;

        document.getElementById('circ-total-loans').textContent = number.format(totalPrestamos);
        document.getElementById('circ-total-returns').textContent = number.format(totalDevoluciones);

        const varInfo = formatVariation(totalPrestamos, totalPrev, circulacion?.variacionPorcentaje);
        const varBadge = document.getElementById('circ-variation');
        varBadge.className = varInfo.cls;
        varBadge.textContent = varInfo.text;

        const hasData = puntos.some(p => (p.prestamos || 0) > 0 || (p.devoluciones || 0) > 0);
        populateAccessibleTable(
            'monthly-chart-table',
            ['Periodo', 'Préstamos', 'Devoluciones'],
            puntos.map(p => [p.etiqueta, p.prestamos, p.devoluciones])
        );

        if (!puntos.length || !hasData || typeof window.Chart !== 'function') {
            toggleChartState('monthly-chart', 'empty');
            return;
        }

        toggleChartState('monthly-chart', 'ready');
        const tokens = getThemeTokens();
        const opts = baseChartOptions(tokens);
        const canvas = document.getElementById(canvasId);
        canvas.setAttribute('aria-label',
            `Préstamos y devoluciones (${circulacion.etiquetaPeriodo || ''}): ${number.format(totalPrestamos)} préstamos y ${number.format(totalDevoluciones)} devoluciones.`);

        const chart = new window.Chart(canvas.getContext('2d'), {
            type: 'line',
            data: {
                labels: puntos.map(p => p.etiqueta),
                datasets: [
                    {
                        label: 'Préstamos',
                        data: puntos.map(p => p.prestamos || 0),
                        borderColor: tokens.primary,
                        backgroundColor: tokens.areaPrimary,
                        borderWidth: 2.5,
                        tension: 0.28,
                        fill: true,
                        pointRadius: puntos.length > 15 ? 2 : 4,
                        pointHoverRadius: 6,
                        pointBackgroundColor: tokens.primary,
                        pointBorderColor: tokens.surfaceCard,
                        pointBorderWidth: 1.5
                    },
                    {
                        label: 'Devoluciones',
                        data: puntos.map(p => p.devoluciones || 0),
                        borderColor: tokens.secondary,
                        backgroundColor: tokens.areaSecondary,
                        borderWidth: 2,
                        borderDash: [5, 4],
                        tension: 0.28,
                        fill: false,
                        pointRadius: puntos.length > 15 ? 2 : 3.5,
                        pointHoverRadius: 5,
                        pointBackgroundColor: tokens.secondary,
                        pointBorderColor: tokens.surfaceCard,
                        pointBorderWidth: 1.5
                    }
                ]
            },
            options: {
                ...opts,
                interaction: { mode: 'index', intersect: false },
                scales: {
                    x: {
                        grid: { display: false },
                        border: { color: tokens.borderHairline },
                        ticks: {
                            color: tokens.inkSlate,
                            font: { family: tokens.fontSans, size: 11 },
                            maxRotation: 0,
                            autoSkip: true,
                            maxTicksLimit: 10
                        }
                    },
                    y: {
                        beginAtZero: true,
                        border: { display: false },
                        grid: { color: tokens.gridLine },
                        ticks: {
                            precision: 0,
                            color: tokens.inkSlate,
                            font: { family: tokens.fontSans, size: 11 }
                        }
                    }
                }
            }
        });
        charts.set(canvasId, chart);
    }

    function renderCategoryChart(categorias) {
        const canvasId = 'category-chart';
        destroyChart(canvasId);
        const rows = categorias || [];

        populateAccessibleTable(
            'category-chart-table',
            ['Categoría', 'Préstamos'],
            rows.map(r => [r.nombre, r.prestamos])
        );

        if (!rows.length || typeof window.Chart !== 'function') {
            toggleChartState('category-chart', 'empty');
            return;
        }

        toggleChartState('category-chart', 'ready');
        const tokens = getThemeTokens();
        const opts = baseChartOptions(tokens);
        const palette = [tokens.primary, tokens.tertiary, tokens.secondary, tokens.muted, tokens.quaternary, tokens.tertiary];
        const canvas = document.getElementById(canvasId);
        canvas.setAttribute('aria-label',
            `Categorías más solicitadas: ${rows.map(r => `${r.nombre} (${r.prestamos})`).join(', ')}.`);

        const chart = new window.Chart(canvas.getContext('2d'), {
            type: 'bar',
            data: {
                labels: rows.map(r => r.nombre),
                datasets: [{
                    label: 'Préstamos',
                    data: rows.map(r => r.prestamos || 0),
                    backgroundColor: rows.map((_, i) => palette[i % palette.length]),
                    borderRadius: 6,
                    borderSkipped: false,
                    barThickness: 20
                }]
            },
            options: {
                ...opts,
                indexAxis: 'y',
                plugins: {
                    ...opts.plugins,
                    legend: { display: false }
                },
                scales: {
                    x: {
                        beginAtZero: true,
                        border: { display: false },
                        grid: { color: tokens.gridLine },
                        ticks: {
                            precision: 0,
                            color: tokens.inkSlate,
                            font: { family: tokens.fontSans, size: 11 }
                        }
                    },
                    y: {
                        grid: { display: false },
                        border: { color: tokens.borderHairline },
                        ticks: {
                            color: tokens.inkPrimary,
                            font: { family: tokens.fontSans, size: 12, weight: '500' }
                        }
                    }
                }
            }
        });
        charts.set(canvasId, chart);
    }

    function renderInventoryChart(distribucion, totalEjemplares) {
        const canvasId = 'inventory-chart';
        destroyChart(canvasId);
        const rows = distribucion || [];
        const total = Number.isFinite(totalEjemplares)
            ? totalEjemplares
            : rows.reduce((acc, r) => acc + (r.cantidad || 0), 0);

        document.getElementById('inventory-total').textContent = number.format(total);
        const legendEl = document.getElementById('inventory-legend');
        legendEl.replaceChildren();

        populateAccessibleTable(
            'inventory-chart-table',
            ['Estado del ejemplar', 'Cantidad', 'Porcentaje'],
            rows.map(r => {
                const pct = total > 0 ? Math.round(((r.cantidad || 0) / total) * 100) : 0;
                return [r.estado, r.cantidad, `${pct}%`];
            })
        );

        if (!rows.length || total === 0 || typeof window.Chart !== 'function') {
            toggleChartState('inventory-chart', 'empty');
            return;
        }

        toggleChartState('inventory-chart', 'ready');
        const tokens = getThemeTokens();
        const opts = baseChartOptions(tokens);

        const colorMap = {
            Disponible: { color: tokens.primary, swatch: 'ed-chart-swatch--primary' },
            Prestado: { color: tokens.secondary, swatch: 'ed-chart-swatch--secondary' },
            Reservado: { color: tokens.tertiary, swatch: 'ed-chart-swatch--tertiary' },
            'No disponible': { color: tokens.quaternary, swatch: 'ed-chart-swatch--quaternary' }
        };

        rows.forEach(r => {
            const li = document.createElement('li');
            const left = document.createElement('span');
            left.className = 'ed-chart-legend-label';
            const sw = document.createElement('span');
            sw.className = `ed-chart-swatch ${(colorMap[r.estado] || colorMap['No disponible']).swatch}`;
            sw.setAttribute('aria-hidden', 'true');
            const name = document.createElement('span');
            name.textContent = r.estado;
            left.append(sw, name);

            const val = document.createElement('span');
            val.className = 'ed-chart-legend-val';
            const pct = total > 0 ? Math.round(((r.cantidad || 0) / total) * 100) : 0;
            val.textContent = `${number.format(r.cantidad)} (${pct}%)`;
            li.append(left, val);
            legendEl.append(li);
        });

        const canvas = document.getElementById(canvasId);
        canvas.setAttribute('aria-label',
            `Estado del inventario físico (${number.format(total)} ejemplares): ${rows.map(r => `${r.estado} ${r.cantidad}`).join(', ')}.`);

        const chart = new window.Chart(canvas.getContext('2d'), {
            type: 'doughnut',
            data: {
                labels: rows.map(r => r.estado),
                datasets: [{
                    data: rows.map(r => r.cantidad || 0),
                    backgroundColor: rows.map(r => (colorMap[r.estado] || colorMap['No disponible']).color),
                    borderColor: tokens.surfaceCard,
                    borderWidth: 2,
                    hoverOffset: 4
                }]
            },
            options: {
                ...opts,
                cutout: '68%',
                plugins: {
                    ...opts.plugins,
                    legend: { display: false }
                }
            }
        });
        charts.set(canvasId, chart);
    }

    function renderStatusChart() {
        const canvasId = 'status-chart';
        destroyChart(canvasId);

        const prestamosRows = latestStatusData.prestamos || [];
        const reservasRows = latestStatusData.reservas || [];
        const allRows = [
            ...prestamosRows.map(r => ['Préstamos', r.estado, r.cantidad]),
            ...reservasRows.map(r => ['Reservas', r.estado, r.cantidad])
        ];
        populateAccessibleTable('status-chart-table', ['Tipo', 'Estado', 'Cantidad'], allRows);

        const activeRows = statusMode === 'reservas' ? reservasRows : prestamosRows;
        const hasAny = activeRows.some(r => (r.cantidad || 0) > 0);
        if (!activeRows.length || !hasAny || typeof window.Chart !== 'function') {
            toggleChartState('status-chart', 'empty');
            return;
        }

        toggleChartState('status-chart', 'ready');
        const tokens = getThemeTokens();
        const opts = baseChartOptions(tokens);

        const colorPorEstado = estado => {
            const k = normalizar(estado);
            if (k === 'vencido' || k === 'expirada') return tokens.statusDangerInk;
            if (k === 'por entregar') return tokens.statusWarningInk;
            if (k === 'activo' || k === 'confirmada') return tokens.primary;
            if (k === 'devuelto' || k === 'atendida') return tokens.secondary;
            if (k === 'pendiente') return tokens.tertiary;
            return tokens.quaternary;
        };

        const canvas = document.getElementById(canvasId);
        const tituloModo = statusMode === 'reservas' ? 'reservas' : 'préstamos';
        canvas.setAttribute('aria-label',
            `Estado actual de ${tituloModo}: ${activeRows.map(r => `${r.estado} ${r.cantidad}`).join(', ')}.`);

        const chart = new window.Chart(canvas.getContext('2d'), {
            type: 'bar',
            plugins: [barValueLabelsPlugin],
            data: {
                labels: activeRows.map(r => r.estado),
                datasets: [{
                    label: statusMode === 'reservas' ? 'Reservas' : 'Préstamos',
                    data: activeRows.map(r => r.cantidad || 0),
                    backgroundColor: activeRows.map(r => colorPorEstado(r.estado)),
                    borderRadius: 6,
                    borderSkipped: false,
                    barThickness: 20
                }]
            },
            options: {
                ...opts,
                indexAxis: 'y',
                layout: { padding: { right: 38 } },
                plugins: {
                    ...opts.plugins,
                    legend: { display: false },
                    barValueLabels: { enabled: true }
                },
                scales: {
                    x: {
                        beginAtZero: true,
                        border: { display: false },
                        grid: { color: tokens.gridLine },
                        ticks: {
                            precision: 0,
                            color: tokens.inkSlate,
                            font: { family: tokens.fontSans, size: 11 }
                        }
                    },
                    y: {
                        grid: { display: false },
                        border: { color: tokens.borderHairline },
                        ticks: {
                            color: tokens.inkPrimary,
                            font: { family: tokens.fontSans, size: 12, weight: '500' }
                        }
                    }
                }
            }
        });
        charts.set(canvasId, chart);
    }

    function renderSparkline(canvasId, series, summaryId, labelUnit) {
        destroyChart(canvasId);
        const canvas = document.getElementById(canvasId);
        const summary = document.getElementById(summaryId);
        if (!canvas || typeof window.Chart !== 'function') return;

        const pts = series || [];
        const values = pts.map(p => p.prestamos || 0);
        const total = values.reduce((a, b) => a + b, 0);
        if (summary) {
            summary.textContent = `${number.format(total)} ${labelUnit} (6 m)`;
        }
        canvas.setAttribute('aria-label',
            `Tendencia últimos 6 meses: ${pts.map(p => `${p.etiqueta} ${p.prestamos}`).join(', ')}.`);

        const tokens = getThemeTokens();
        const chart = new window.Chart(canvas.getContext('2d'), {
            type: 'line',
            data: {
                labels: pts.map(p => p.etiqueta),
                datasets: [{
                    data: values,
                    borderColor: tokens.primary,
                    backgroundColor: tokens.areaPrimary,
                    borderWidth: 2,
                    fill: true,
                    tension: 0.32,
                    pointRadius: 0,
                    pointHoverRadius: 3
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                animation: { duration: reducedMotion ? 0 : 450 },
                plugins: {
                    legend: { display: false },
                    tooltip: { enabled: false }
                },
                scales: {
                    x: { display: false },
                    y: { display: false, beginAtZero: true }
                }
            }
        });
        charts.set(canvasId, chart);
    }

    function renderKpiEnhancements(data) {
        // 1. Lectores registrados: sparkline + variación mes actual vs anterior
        const lectoresMes = data.lectoresMesActual || 0;
        const lectoresPrev = data.lectoresMesAnterior || 0;
        const readersVar = formatVariation(lectoresMes, lectoresPrev, data.variacionLectoresPorcentaje);
        const readersBadge = document.getElementById('readers-variation');
        if (readersBadge) {
            readersBadge.className = readersVar.cls;
            readersBadge.textContent = readersVar.text;
        }
        renderSparkline('spark-readers', data.lectoresPorMes || [], 'spark-readers-summary', 'altas');

        // 2. Préstamos activos: sparkline últimos 6 meses + variación mes actual vs anterior
        const mesesPrestamos = data.prestamosPorMes || [];
        const pMesActual = mesesPrestamos.length ? (mesesPrestamos[mesesPrestamos.length - 1].prestamos || 0) : 0;
        const pMesPrev = mesesPrestamos.length >= 2 ? (mesesPrestamos[mesesPrestamos.length - 2].prestamos || 0) : 0;
        const loansVar = formatVariation(pMesActual, pMesPrev, null);
        const loansBadge = document.getElementById('loans-variation');
        if (loansBadge) {
            loansBadge.className = loansVar.cls;
            loansBadge.textContent = loansVar.text;
        }
        renderSparkline('spark-loans', mesesPrestamos, 'spark-loans-summary', 'préstamos');

        // 3. Proporción de vencidos (barra CSS nativa <progress>, sin Chart.js ni inline styles)
        const enCurso = data.prestamosActivos || 0;
        const vencidos = data.prestamosVencidos || 0;
        const progress = document.getElementById('overdue-progress');
        const ratioText = document.getElementById('overdue-ratio-text');
        const pct = enCurso > 0 ? Math.min(100, Math.round((vencidos / enCurso) * 100)) : 0;
        if (progress) {
            progress.max = 100;
            progress.value = pct;
            progress.setAttribute('aria-label', enCurso > 0
                ? `${vencidos} de ${enCurso} préstamos en curso están vencidos (${pct}%)`
                : 'Sin préstamos en curso');
        }
        if (ratioText) {
            ratioText.textContent = enCurso > 0
                ? `${pct}% de ${number.format(enCurso)} en curso`
                : 'Sin préstamos en curso';
        }
    }

    function renderLoans(rows) {
        const tbody = document.getElementById('recent-loans');
        tbody.replaceChildren();
        if (!rows.length) {
            const tr = document.createElement('tr'), td = document.createElement('td');
            td.colSpan = 5;
            td.className = 'text-secondary py-4 text-center';
            td.textContent = 'Todavía no hay préstamos registrados.';
            tr.append(td);
            tbody.append(tr);
            return;
        }
        rows.forEach(row => {
            const tr = document.createElement('tr');
            const user = document.createElement('td');
            const initials = String(row.usuario || '?').split(/\s+/).filter(Boolean).slice(0, 2)
                .map(part => part.charAt(0)).join('').toUpperCase();
            const avatar = document.createElement('span');
            avatar.className = 'avatar avatar-blue';
            avatar.textContent = initials;
            user.append(avatar, document.createTextNode(row.usuario || 'Usuario sin nombre'));

            const book = document.createElement('td');
            book.textContent = row.libro || 'Libro sin título';

            const state = String(row.estado || 'Sin estado');
            const isPendingDelivery = normalizar(state).includes('por entregar');

            const dateCell = document.createElement('td');
            if (row.fechaPrestamo) {
                const date = document.createElement('time');
                date.dateTime = row.fechaPrestamo;
                date.textContent = new Date(row.fechaPrestamo).toLocaleDateString('es-PE');
                dateCell.append(date);
            } else {
                dateCell.textContent = isPendingDelivery ? 'Pendiente de entrega' : '—';
            }

            const dueCell = document.createElement('td');
            if (row.fechaVencimiento) {
                const due = document.createElement('time');
                due.dateTime = row.fechaVencimiento;
                due.textContent = new Date(row.fechaVencimiento).toLocaleDateString('es-PE');
                dueCell.append(due);
            } else {
                dueCell.textContent = isPendingDelivery ? 'Pendiente de entrega' : '—';
            }

            const statusCell = document.createElement('td');
            const status = document.createElement('span');
            status.className = isPendingDelivery
                ? 'ed-badge ed-badge--warning'
                : ('status ' + (normalizar(state).includes('devuelt')
                    ? 'status-returned'
                    : normalizar(state).includes('vencid')
                        ? 'status-overdue'
                        : 'status-active'));
            status.textContent = state;
            statusCell.append(status);

            tr.append(user, book, dateCell, dueCell, statusCell);
            tbody.append(tr);
        });
    }

    function renderPopular(rows) {
        const list = document.getElementById('popular-books');
        list.replaceChildren();
        if (!rows.length) {
            const note = document.createElement('li');
            note.className = 'text-secondary small';
            note.textContent = 'Aún no hay préstamos registrados.';
            list.append(note);
            return;
        }
        rows.forEach((row, index) => {
            const item = document.createElement('li');
            const rank = document.createElement('span');
            rank.className = 'rank';
            rank.textContent = String(index + 1);
            const info = document.createElement('span');
            info.className = 'book-info';
            const title = document.createElement('b');
            title.textContent = row.titulo || 'Libro sin título';
            const author = document.createElement('small');
            author.textContent = row.autores || 'Autor sin registrar';
            info.append(title, author);
            const count = document.createElement('span');
            count.className = 'loan-count';
            count.textContent = `${number.format(row.prestamos)} préstamos`;
            item.append(rank, info, count);
            list.append(item);
        });
    }

    function filtrar() {
        const term = normalizar(searchInput.value.trim());
        let count = 0;
        items.forEach(item => {
            item.hidden = !normalizar(item.textContent).includes(term);
            if (!item.hidden) count++;
        });
        empty.hidden = count > 0;
    }

    async function cargarReportes() {
        refreshBtn.disabled = true;
        refreshBtn.setAttribute('aria-busy', 'true');
        errorBox.hidden = true;
        message.hidden = false;
        message.className = 'alert alert-info ed-notice py-2 px-3 mb-4';
        message.textContent = 'Cargando datos de la biblioteca…';
        toggleChartState('monthly-chart', 'loading');
        toggleChartState('inventory-chart', 'loading');
        toggleChartState('category-chart', 'loading');
        toggleChartState('status-chart', 'loading');

        try {
            const periodo = periodSelect ? periodSelect.value : '6m';
            const response = await fetch(`${endpoint}?periodo=${encodeURIComponent(periodo)}`, {
                headers: { Accept: 'application/json' }
            });
            if (!response.ok) throw new Error(`HTTP ${response.status}`);
            const data = await response.json();

            setMetric('metric-books', data.totalLibros);
            setMetric('metric-copies', data.totalEjemplares);
            setMetric('metric-users', data.totalUsuarios);
            setMetric('metric-readers', data.totalLectores);
            setMetric('metric-active-loans', data.prestamosActivos);
            setMetric('metric-overdue', data.prestamosVencidos);

            renderKpiEnhancements(data);
            renderCirculationChart(data.circulacion);
            renderInventoryChart(data.distribucionEjemplares, data.totalEjemplares);
            renderCategoryChart(data.categoriasMasSolicitadas);
            latestStatusData = {
                prestamos: data.estadosPrestamos || [],
                reservas: data.estadosReservas || []
            };
            renderStatusChart();
            renderLoans(data.ultimosPrestamos || []);
            renderPopular(data.librosMasPrestados || []);

            message.className = 'small text-secondary mb-3';
            message.textContent = `Préstamos entregados en el mes actual: ${number.format(data.prestamosMes || 0)}.`;
        } catch (failure) {
            message.hidden = true;
            if (errorText) {
                errorText.textContent = `No se pudieron cargar los reportes (${failure.message || 'error de conexión'}). Revisa la conexión y vuelve a intentarlo.`;
            }
            errorBox.hidden = false;
            destroyChart('monthly-chart');
            destroyChart('inventory-chart');
            destroyChart('category-chart');
            destroyChart('status-chart');
            destroyChart('spark-readers');
            destroyChart('spark-loans');
            toggleChartState('monthly-chart', 'error');
            toggleChartState('inventory-chart', 'empty');
            toggleChartState('category-chart', 'empty');
            toggleChartState('status-chart', 'empty');
        } finally {
            refreshBtn.disabled = false;
            refreshBtn.removeAttribute('aria-busy');
            filtrar();
        }
    }

    async function actualizarSoloPeriodo() {
        if (!periodSelect) return;
        const periodo = periodSelect.value;
        periodSelect.disabled = true;
        toggleChartState('monthly-chart', 'loading');
        try {
            const response = await fetch(`${circulacionEndpoint}?periodo=${encodeURIComponent(periodo)}`, {
                headers: { Accept: 'application/json' }
            });
            if (!response.ok) throw new Error(`HTTP ${response.status}`);
            const serie = await response.json();
            renderCirculationChart(serie);
        } catch (failure) {
            destroyChart('monthly-chart');
            toggleChartState('monthly-chart', 'error');
        } finally {
            periodSelect.disabled = false;
            filtrar();
        }
    }

    let healthLoading = false;
    let poolLoading = false;

    async function consultarSalud() {
        if (healthLoading) return;
        healthLoading = true;
        const badge = document.getElementById('health-status');
        const checked = document.getElementById('health-checked');
        const button = document.getElementById('health-refresh');
        button.disabled = true;
        badge.className = 'badge text-bg-secondary';
        badge.textContent = 'Consultando…';
        try {
            const response = await fetch(healthEndpoint, { headers: { Accept: 'application/json' } });
            const data = await response.json();
            const state = String(data.status || 'UNKNOWN').toUpperCase();
            if (!response.ok && state !== 'DOWN' && state !== 'OUT_OF_SERVICE') throw new Error();
            badge.className = `badge ${state === 'UP' ? 'text-bg-success' : 'text-bg-danger'}`;
            badge.textContent = state === 'UP' ? 'Sistema operativo' : `Estado: ${state}`;
            checked.textContent = `Última consulta: ${new Intl.DateTimeFormat('es-PE', { dateStyle: 'short', timeStyle: 'medium' }).format(new Date())}`;
        } catch (failure) {
            badge.className = 'badge text-bg-danger';
            badge.textContent = 'No se pudo consultar';
            checked.textContent = 'Verifica la conexión y vuelve a intentarlo.';
        } finally {
            healthLoading = false;
            button.disabled = false;
        }
    }

    async function consultarPool() {
        if (poolLoading) return;
        poolLoading = true;
        const button = document.getElementById('pool-refresh');
        const status = document.getElementById('pool-status');
        const checked = document.getElementById('pool-checked');
        button.disabled = true;
        status.className = 'badge text-bg-secondary';
        status.textContent = 'Consultando';
        try {
            const metrics = [
                ['hikaricp.connections.active', 'pool-active'],
                ['hikaricp.connections.idle', 'pool-idle'],
                ['hikaricp.connections.pending', 'pool-pending'],
                ['hikaricp.connections.max', 'pool-max']
            ];
            const values = await Promise.all(metrics.map(async ([metricName, elementId]) => {
                const url = new URL(`${poolMetricsEndpoint}/${metricName}`, window.location.href);
                const response = await fetch(url, { headers: { Accept: 'application/json' } });
                if (!response.ok) throw new Error(`HTTP ${response.status}`);
                const metric = await response.json();
                const value = metric.measurements?.find(item => item.statistic === 'VALUE')?.value;
                if (!Number.isFinite(value)) throw new Error('Métrica no disponible');
                return [elementId, value];
            }));
            const pool = Object.fromEntries(values.map(([id, value]) => [id, value]));
            values.forEach(([id, value]) => { document.getElementById(id).textContent = number.format(value); });
            const saturated = pool['pool-pending'] > 0 || pool['pool-active'] >= pool['pool-max'];
            status.className = `badge ${saturated ? 'text-bg-warning' : 'text-bg-success'}`;
            status.textContent = saturated ? 'Pool bajo presión' : 'Pool disponible';
            checked.textContent = `Última consulta: ${new Intl.DateTimeFormat('es-PE', { dateStyle: 'short', timeStyle: 'medium' }).format(new Date())}`;
        } catch (failure) {
            status.className = 'badge text-bg-danger';
            status.textContent = 'Métricas no disponibles';
            checked.textContent = 'No se pudieron consultar las conexiones del pool.';
        } finally {
            poolLoading = false;
            button.disabled = false;
        }
    }

    searchForm.addEventListener('submit', event => { event.preventDefault(); filtrar(); });
    searchInput.addEventListener('input', filtrar);
    refreshBtn.addEventListener('click', cargarReportes);
    if (errorRetryBtn) errorRetryBtn.addEventListener('click', cargarReportes);
    if (periodSelect) periodSelect.addEventListener('change', actualizarSoloPeriodo);
    if (periodRetryBtn) periodRetryBtn.addEventListener('click', actualizarSoloPeriodo);
    if (statusModeLoansBtn) {
        statusModeLoansBtn.addEventListener('click', () => {
            statusMode = 'prestamos';
            statusModeLoansBtn.setAttribute('aria-pressed', 'true');
            if (statusModeReservationsBtn) statusModeReservationsBtn.setAttribute('aria-pressed', 'false');
            renderStatusChart();
            filtrar();
        });
    }
    if (statusModeReservationsBtn) {
        statusModeReservationsBtn.addEventListener('click', () => {
            statusMode = 'reservas';
            statusModeReservationsBtn.setAttribute('aria-pressed', 'true');
            if (statusModeLoansBtn) statusModeLoansBtn.setAttribute('aria-pressed', 'false');
            renderStatusChart();
            filtrar();
        });
    }
    document.getElementById('health-refresh').addEventListener('click', consultarSalud);
    document.getElementById('pool-refresh').addEventListener('click', consultarPool);

    searchInput.value = new URLSearchParams(location.search).get('q') || '';
    filtrar();
    cargarReportes();

    if (window.Auth && Auth.hasRole(['ADMINISTRADOR'])) {
        consultarSalud();
        window.setInterval(consultarSalud, 60000);
        consultarPool();
        window.setInterval(consultarPool, 60000);
    }
})();
