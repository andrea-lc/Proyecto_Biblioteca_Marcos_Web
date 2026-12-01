package com.bibliot.gestion_biblioteca.repository;

import com.bibliot.gestion_biblioteca.entities.Usuario;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface UsuarioRepository extends JpaRepository<Usuario, Integer> {
    Optional<Usuario> findByEmail(String email);

    Optional<Usuario> findByDni(String dni);

    List<Usuario> findByNombresContainingIgnoreCase(String nombres);

    List<Usuario> findByRolNombreIn(List<String> nombres);

    long countByRolNombreIgnoreCase(String nombre);

    @Query("SELECT YEAR(u.fechaRegistro), MONTH(u.fechaRegistro), COUNT(u.idUsuario) FROM Usuario u "
            + "WHERE UPPER(u.rol.nombre) = 'LECTOR' AND u.fechaRegistro IS NOT NULL "
            + "AND u.fechaRegistro >= :desde AND u.fechaRegistro < :hasta "
            + "GROUP BY YEAR(u.fechaRegistro), MONTH(u.fechaRegistro)")
    List<Object[]> contarLectoresPorMes(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);

    @Query("SELECT COUNT(u.idUsuario) FROM Usuario u "
            + "WHERE UPPER(u.rol.nombre) = 'LECTOR' AND u.fechaRegistro IS NOT NULL "
            + "AND u.fechaRegistro >= :desde AND u.fechaRegistro < :hasta")
    long contarLectoresEntreFechas(@Param("desde") LocalDateTime desde, @Param("hasta") LocalDateTime hasta);

    boolean existsByEmail(String email);

    boolean existsByDni(String dni);
}
