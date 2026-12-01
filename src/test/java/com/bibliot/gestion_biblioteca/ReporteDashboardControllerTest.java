package com.bibliot.gestion_biblioteca;

import com.bibliot.gestion_biblioteca.segurity.JwtService;
import org.junit.jupiter.api.Assumptions;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest(properties = {
        "spring.jpa.hibernate.ddl-auto=none",
        "spring.jpa.properties.hibernate.search.backend.directory.type=local-heap",
        "bibliot.search.reindex-on-startup=false",
        "spring.sql.init.mode=never"
})
@AutoConfigureMockMvc
class ReporteDashboardControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JwtService jwtService;

    @Value("${spring.datasource.url:}")
    private String datasourceUrl;

    @Test
    void endpointsDashboardRespondenYProtegenPorRol() throws Exception {
        String urlLower = datasourceUrl == null ? "" : datasourceUrl.toLowerCase();
        boolean esBaseDesarrollo = (urlLower.contains("localhost") || urlLower.contains("127.0.0.1"))
                && urlLower.contains("gestion_biblioteca")
                && !urlLower.contains("prod");
        Assumptions.assumeTrue(esBaseDesarrollo,
                "Prueba omitida: el datasource configurado no apunta a la base local de desarrollo (gestion_biblioteca).");

        String adminToken = jwtService.generateToken("admin@bibliot.com", "ADMINISTRADOR", 1, "Helena Lopez");
        String lectorToken = jwtService.generateToken("lector@bibliot.com", "LECTOR", 999, "Lector Prueba");

        // Calentamiento inicial de consultas JPA/Hibernate (solo lectura GET)
        mockMvc.perform(get("/api/bibliotecario/reportes/dashboard?periodo=6m")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk());

        long inicioFull = System.nanoTime();
        MvcResult fullResult = mockMvc.perform(get("/api/bibliotecario/reportes/dashboard?periodo=6m")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.circulacion.periodo").value("6m"))
                .andExpect(jsonPath("$.distribucionEjemplares").isArray())
                .andExpect(jsonPath("$.estadosPrestamos").isArray())
                .andExpect(jsonPath("$.estadosReservas").isArray())
                .andReturn();
        double msFull = (System.nanoTime() - inicioFull) / 1_000_000.0;

        long inicioPeriodo = System.nanoTime();
        MvcResult periodoResult = mockMvc.perform(get("/api/bibliotecario/reportes/dashboard/circulacion?periodo=30d")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.periodo").value("30d"))
                .andExpect(jsonPath("$.puntos.length()").value(30))
                .andReturn();
        double msPeriodo = (System.nanoTime() - inicioPeriodo) / 1_000_000.0;

        mockMvc.perform(get("/api/bibliotecario/reportes/dashboard?periodo=6m")
                        .header("Authorization", "Bearer " + lectorToken))
                .andExpect(status().isForbidden());

        System.out.printf("TIMING_DASHBOARD_MS=%.2f TIMING_CIRCULACION_30D_MS=%.2f%n", msFull, msPeriodo);
        System.out.println("DASHBOARD_JSON_BYTES=" + fullResult.getResponse().getContentAsByteArray().length);
        System.out.println("CIRCULACION_30D_BYTES=" + periodoResult.getResponse().getContentAsByteArray().length);
    }
}
