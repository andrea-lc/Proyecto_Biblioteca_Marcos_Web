package com.bibliot.gestion_biblioteca.repository;

import com.bibliot.gestion_biblioteca.entities.Devolucion;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface DevolucionRepository extends JpaRepository<Devolucion, Integer> {
    // Encuentra la devolución asociada a un préstamo específico
    Optional<Devolucion> findByPrestamoIdPrestamo(Integer idPrestamo);

    List<Devolucion> findByPrestamoUsuarioIdUsuario(Integer idUsuario);

    @Query("SELECT d.prestamo.idPrestamo, d.fechaDevolucion FROM Devolucion d WHERE d.prestamo.idPrestamo IN :prestamoIds")
    List<Object[]> fechasDevolucionDePrestamos(@Param("prestamoIds") List<Integer> prestamoIds);

    @Query("SELECT YEAR(d.fechaDevolucion), MONTH(d.fechaDevolucion), COUNT(d.idDevolucion) FROM Devolucion d "
            + "WHERE d.fechaDevolucion >= :desde AND d.fechaDevolucion < :hasta "
            + "GROUP BY YEAR(d.fechaDevolucion), MONTH(d.fechaDevolucion)")
    List<Object[]> contarPorMes(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);

    @Query("SELECT YEAR(d.fechaDevolucion), MONTH(d.fechaDevolucion), DAY(d.fechaDevolucion), COUNT(d.idDevolucion) FROM Devolucion d "
            + "WHERE d.fechaDevolucion >= :desde AND d.fechaDevolucion < :hasta "
            + "GROUP BY YEAR(d.fechaDevolucion), MONTH(d.fechaDevolucion), DAY(d.fechaDevolucion)")
    List<Object[]> contarPorDia(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);

    @Query("SELECT COUNT(d.idDevolucion) FROM Devolucion d WHERE d.fechaDevolucion >= :desde AND d.fechaDevolucion < :hasta")
    long contarEntreFechas(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);
}