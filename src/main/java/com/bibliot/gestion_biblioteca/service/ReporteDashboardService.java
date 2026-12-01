package com.bibliot.gestion_biblioteca.service;

import com.bibliot.gestion_biblioteca.repository.*;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.time.format.TextStyle;
import java.util.*;

@Service
@RequiredArgsConstructor
public class ReporteDashboardService {
    private static final Locale ES_LOCALE = Locale.forLanguageTag("es-PE");
    private static final DateTimeFormatter DIA_MES_FMT = DateTimeFormatter.ofPattern("dd/MM", ES_LOCALE);

    private final LibroRepository libros;
    private final UsuarioRepository usuarios;
    private final PrestamoRepository prestamos;
    private final DevolucionRepository devoluciones;
    private final EjemplarRepository ejemplares;
    private final ReservaRepository reservas;
    private final LibroCategoriaRepository libroCategorias;
    private final LibroAutorRepository libroAutores;

    @Value("${bibliot.timezone:America/Lima}")
    private String configuredTimezone;

    public record Mes(String etiqueta, long prestamos) {
    }

    public record PuntoSerie(String etiqueta, long prestamos, long devoluciones) {
    }

    public record SerieCirculacion(String periodo, String etiquetaPeriodo, long totalPrestamos,
            long totalDevoluciones, long totalPrestamosAnterior,
            Double variacionPorcentaje, List<PuntoSerie> puntos) {
    }

    public record EstadoConteo(String estado, long cantidad) {
    }

    public record CategoriaMasSolicitada(String nombre, long prestamos) {
    }

    public record PrestamoReciente(String usuario, String libro, LocalDateTime fechaPrestamo,
            LocalDateTime fechaVencimiento, String estado) {
    }

    public record LibroPopular(String titulo, String autores, long prestamos) {
    }

    public record Resumen(long totalLibros, long totalEjemplares, long totalUsuarios, long totalLectores,
            long prestamosActivos, long prestamosVencidos, long prestamosMes,
            SerieCirculacion circulacion,
            List<Mes> prestamosPorMes,
            List<EstadoConteo> distribucionEjemplares,
            List<EstadoConteo> estadosPrestamos,
            List<EstadoConteo> estadosReservas,
            List<Mes> lectoresPorMes,
            long lectoresMesActual,
            long lectoresMesAnterior,
            Double variacionLectoresPorcentaje,
            List<CategoriaMasSolicitada> categoriasMasSolicitadas,
            List<PrestamoReciente> ultimosPrestamos,
            List<LibroPopular> librosMasPrestados) {
    }

    @Transactional(readOnly = true)
    public Resumen obtenerResumen(String periodoRaw) {
        ZoneId zone = resolverZona();
        LocalDateTime ahora = LocalDateTime.now(zone);
        YearMonth mesActual = YearMonth.from(ahora);
        YearMonth mesAnterior = mesActual.minusMonths(1);
        LocalDateTime inicioMesActual = mesActual.atDay(1).atStartOfDay();
        LocalDateTime finMesActual = mesActual.plusMonths(1).atDay(1).atStartOfDay();
        LocalDateTime inicioMesAnterior = mesAnterior.atDay(1).atStartOfDay();

        SerieCirculacion circulacion = construirSerieCirculacion(periodoRaw, zone);
        List<Mes> serie6Meses = construirSerieMensualPrestamos(mesActual, 6);

        List<CategoriaMasSolicitada> categorias = libroCategorias
                .categoriasPopularesDashboard(PageRequest.of(0, 6)).stream()
                .map(fila -> new CategoriaMasSolicitada((String) fila[0], ((Number) fila[1]).longValue()))
                .toList();

        List<Object[]> filasPopulares = prestamos.librosPopularesDashboard(PageRequest.of(0, 5));
        List<Integer> idsPopulares = filasPopulares.stream()
                .map(fila -> ((Number) fila[0]).intValue()).toList();
        Map<Integer, List<String>> autoresPorLibro = new HashMap<>();
        if (!idsPopulares.isEmpty()) {
            for (Object[] fila : libroAutores.autoresDeLibros(idsPopulares)) {
                autoresPorLibro.computeIfAbsent(((Number) fila[0]).intValue(), ignored -> new ArrayList<>())
                        .add((String) fila[1]);
            }
        }
        List<LibroPopular> populares = filasPopulares.stream()
                .map(fila -> {
                    Integer idLibro = ((Number) fila[0]).intValue();
                    return new LibroPopular((String) fila[1],
                            String.join(", ", autoresPorLibro.getOrDefault(idLibro, List.of())),
                            ((Number) fila[2]).longValue());
                })
                .toList();

        List<PrestamoReciente> recientes = prestamos.ultimosParaDashboard(ahora, PageRequest.of(0, 6)).stream()
                .map(fila -> new PrestamoReciente((String) fila[0], (String) fila[1],
                        (LocalDateTime) fila[2], (LocalDateTime) fila[3], (String) fila[4]))
                .toList();

        List<EstadoConteo> distEjemplares = construirDistribucionEjemplares();
        List<EstadoConteo> estPrestamos = mapearEstadosOrdenados(
                prestamos.contarEstadosDashboard(ahora),
                List.of("Activo", "Por entregar", "Vencido", "Devuelto", "Cancelado"));
        List<EstadoConteo> estReservas = mapearEstadosOrdenados(
                reservas.contarEstadosDashboard(ahora),
                List.of("Pendiente", "Confirmada", "Atendida", "Expirada", "Cancelada"));

        List<Mes> lectoresPorMes = construirSerieMensualLectores(mesActual, 6);
        long lectoresMes = usuarios.contarLectoresEntreFechas(inicioMesActual, finMesActual);
        long lectoresPrev = usuarios.contarLectoresEntreFechas(inicioMesAnterior, inicioMesActual);

        return new Resumen(
                libros.count(),
                ejemplares.count(),
                usuarios.count(),
                usuarios.countByRolNombreIgnoreCase("LECTOR"),
                prestamos.contarPendientesDashboard(),
                prestamos.contarVencidosDashboard(ahora),
                prestamos.contarEntreFechas(inicioMesActual, finMesActual),
                circulacion,
                serie6Meses,
                distEjemplares,
                estPrestamos,
                estReservas,
                lectoresPorMes,
                lectoresMes,
                lectoresPrev,
                calcularVariacion(lectoresMes, lectoresPrev),
                categorias,
                recientes,
                populares);
    }

    @Transactional(readOnly = true)
    public SerieCirculacion obtenerSerieCirculacion(String periodoRaw) {
        return construirSerieCirculacion(periodoRaw, resolverZona());
    }

    private ZoneId resolverZona() {
        try {
            return ZoneId.of(configuredTimezone != null && !configuredTimezone.isBlank()
                    ? configuredTimezone.trim()
                    : "America/Lima");
        } catch (Exception ex) {
            return ZoneId.of("America/Lima");
        }
    }

    private String normalizarPeriodo(String raw) {
        if (raw == null)
            return "6m";
        return switch (raw.trim().toLowerCase(Locale.ROOT)) {
            case "7d", "30d", "6m", "12m" -> raw.trim().toLowerCase(Locale.ROOT);
            default -> "6m";
        };
    }

    private SerieCirculacion construirSerieCirculacion(String periodoRaw, ZoneId zone) {
        String periodo = normalizarPeriodo(periodoRaw);
        LocalDate hoy = LocalDate.now(zone);

        if ("7d".equals(periodo) || "30d".equals(periodo)) {
            int dias = "7d".equals(periodo) ? 7 : 30;
            LocalDate primerDia = hoy.minusDays(dias - 1L);
            LocalDateTime desde = primerDia.atStartOfDay();
            LocalDateTime hasta = hoy.plusDays(1).atStartOfDay();
            LocalDateTime prevDesde = primerDia.minusDays(dias).atStartOfDay();

            Map<LocalDate, Long> mapaPrestamos = new HashMap<>();
            Map<LocalDate, Long> mapaDevoluciones = new HashMap<>();
            for (Object[] fila : prestamos.contarPorDia(desde, hasta)) {
                LocalDate fecha = LocalDate.of(((Number) fila[0]).intValue(),
                        ((Number) fila[1]).intValue(), ((Number) fila[2]).intValue());
                mapaPrestamos.put(fecha, ((Number) fila[3]).longValue());
            }
            for (Object[] fila : devoluciones.contarPorDia(desde, hasta)) {
                LocalDate fecha = LocalDate.of(((Number) fila[0]).intValue(),
                        ((Number) fila[1]).intValue(), ((Number) fila[2]).intValue());
                mapaDevoluciones.put(fecha, ((Number) fila[3]).longValue());
            }

            List<PuntoSerie> puntos = new ArrayList<>(dias);
            long totalPrestamos = 0;
            long totalDevoluciones = 0;
            for (int i = 0; i < dias; i++) {
                LocalDate d = primerDia.plusDays(i);
                long p = mapaPrestamos.getOrDefault(d, 0L);
                long dv = mapaDevoluciones.getOrDefault(d, 0L);
                totalPrestamos += p;
                totalDevoluciones += dv;
                puntos.add(new PuntoSerie(d.format(DIA_MES_FMT), p, dv));
            }
            long prevTotal = prestamos.contarEntreFechas(prevDesde, desde);
            String label = "7d".equals(periodo) ? "Últimos 7 días" : "Últimos 30 días";
            return new SerieCirculacion(periodo, label, totalPrestamos, totalDevoluciones,
                    prevTotal, calcularVariacion(totalPrestamos, prevTotal), puntos);
        }

        int meses = "12m".equals(periodo) ? 12 : 6;
        YearMonth mesActual = YearMonth.from(hoy);
        YearMonth primerMes = mesActual.minusMonths(meses - 1L);
        LocalDateTime desde = primerMes.atDay(1).atStartOfDay();
        LocalDateTime hasta = mesActual.plusMonths(1).atDay(1).atStartOfDay();
        LocalDateTime prevDesde = primerMes.minusMonths(meses).atDay(1).atStartOfDay();

        Map<YearMonth, Long> mapaPrestamos = new HashMap<>();
        Map<YearMonth, Long> mapaDevoluciones = new HashMap<>();
        for (Object[] fila : prestamos.contarPorMes(desde, hasta)) {
            YearMonth ym = YearMonth.of(((Number) fila[0]).intValue(), ((Number) fila[1]).intValue());
            mapaPrestamos.put(ym, ((Number) fila[2]).longValue());
        }
        for (Object[] fila : devoluciones.contarPorMes(desde, hasta)) {
            YearMonth ym = YearMonth.of(((Number) fila[0]).intValue(), ((Number) fila[1]).intValue());
            mapaDevoluciones.put(ym, ((Number) fila[2]).longValue());
        }

        List<PuntoSerie> puntos = new ArrayList<>(meses);
        long totalPrestamos = 0;
        long totalDevoluciones = 0;
        for (int i = 0; i < meses; i++) {
            YearMonth ym = primerMes.plusMonths(i);
            long p = mapaPrestamos.getOrDefault(ym, 0L);
            long dv = mapaDevoluciones.getOrDefault(ym, 0L);
            totalPrestamos += p;
            totalDevoluciones += dv;
            String etiquetaMes = ym.getMonth().getDisplayName(TextStyle.SHORT, ES_LOCALE);
            String etiqueta = meses > 6 ? etiquetaMes + " " + String.valueOf(ym.getYear()).substring(2) : etiquetaMes;
            puntos.add(new PuntoSerie(etiqueta, p, dv));
        }
        long prevTotal = prestamos.contarEntreFechas(prevDesde, desde);
        String label = meses == 12 ? "Últimos 12 meses" : "Últimos 6 meses";
        return new SerieCirculacion(periodo, label, totalPrestamos, totalDevoluciones,
                prevTotal, calcularVariacion(totalPrestamos, prevTotal), puntos);
    }

    private List<Mes> construirSerieMensualPrestamos(YearMonth mesActual, int meses) {
        YearMonth primerMes = mesActual.minusMonths(meses - 1L);
        LocalDateTime desde = primerMes.atDay(1).atStartOfDay();
        LocalDateTime hasta = mesActual.plusMonths(1).atDay(1).atStartOfDay();
        Map<YearMonth, Long> mapa = new HashMap<>();
        for (Object[] fila : prestamos.contarPorMes(desde, hasta)) {
            mapa.put(YearMonth.of(((Number) fila[0]).intValue(), ((Number) fila[1]).intValue()),
                    ((Number) fila[2]).longValue());
        }
        List<Mes> lista = new ArrayList<>(meses);
        for (int i = 0; i < meses; i++) {
            YearMonth ym = primerMes.plusMonths(i);
            lista.add(new Mes(ym.getMonth().getDisplayName(TextStyle.SHORT, ES_LOCALE), mapa.getOrDefault(ym, 0L)));
        }
        return lista;
    }

    private List<Mes> construirSerieMensualLectores(YearMonth mesActual, int meses) {
        YearMonth primerMes = mesActual.minusMonths(meses - 1L);
        LocalDateTime desde = primerMes.atDay(1).atStartOfDay();
        LocalDateTime hasta = mesActual.plusMonths(1).atDay(1).atStartOfDay();
        Map<YearMonth, Long> mapa = new HashMap<>();
        for (Object[] fila : usuarios.contarLectoresPorMes(desde, hasta)) {
            mapa.put(YearMonth.of(((Number) fila[0]).intValue(), ((Number) fila[1]).intValue()),
                    ((Number) fila[2]).longValue());
        }
        List<Mes> lista = new ArrayList<>(meses);
        for (int i = 0; i < meses; i++) {
            YearMonth ym = primerMes.plusMonths(i);
            lista.add(new Mes(ym.getMonth().getDisplayName(TextStyle.SHORT, ES_LOCALE), mapa.getOrDefault(ym, 0L)));
        }
        return lista;
    }

    private List<EstadoConteo> construirDistribucionEjemplares() {
        Map<String, Long> agrupado = new LinkedHashMap<>();
        agrupado.put("Disponible", 0L);
        agrupado.put("Prestado", 0L);
        agrupado.put("Reservado", 0L);
        agrupado.put("No disponible", 0L);
        for (Object[] fila : ejemplares.contarPorEstado()) {
            String raw = fila[0] == null ? "" : String.valueOf(fila[0]).trim().toLowerCase(Locale.ROOT);
            long count = ((Number) fila[1]).longValue();
            if (raw.equals("disponible"))
                agrupado.merge("Disponible", count, Long::sum);
            else if (raw.equals("prestado"))
                agrupado.merge("Prestado", count, Long::sum);
            else if (raw.equals("reservado"))
                agrupado.merge("Reservado", count, Long::sum);
            else
                agrupado.merge("No disponible", count, Long::sum);
        }
        return agrupado.entrySet().stream()
                .filter(e -> e.getValue() > 0)
                .map(e -> new EstadoConteo(e.getKey(), e.getValue()))
                .toList();
    }

    private List<EstadoConteo> mapearEstadosOrdenados(List<Object[]> filas, List<String> orden) {
        Map<String, Long> mapa = new LinkedHashMap<>();
        orden.forEach(e -> mapa.put(e, 0L));
        for (Object[] fila : filas) {
            mapa.merge(String.valueOf(fila[0]), ((Number) fila[1]).longValue(), Long::sum);
        }
        return mapa.entrySet().stream()
                .map(e -> new EstadoConteo(e.getKey(), e.getValue()))
                .toList();
    }

    private Double calcularVariacion(long actual, long anterior) {
        if (anterior <= 0)
            return null;
        double pct = ((double) (actual - anterior) / (double) anterior) * 100.0;
        return Math.round(pct * 10.0) / 10.0;
    }
}