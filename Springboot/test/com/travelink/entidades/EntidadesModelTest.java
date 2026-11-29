package com.travelink.entidades;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.Date;

import static org.junit.jupiter.api.Assertions.*;

public class EntidadesModelTest {

    @Test
    @DisplayName("Reserva: verificación de getters, setters y cálculos")
    void testReservaModel() {
        Reserva r = new Reserva();
        r.setIdReserva(100);
        r.setCodigoReserva("TRV-2026-999");
        r.setIdUsuario(10);
        r.setIdAgencia(2);
        r.setIdTourFecha(50);
        r.setTotal(new BigDecimal("450.00"));
        r.setEstado("CONFIRMADA");
        r.setFechaRegistro(new Date());
        r.setMotivoCancelacion("Cambio de fecha");

        assertEquals(100, r.getIdReserva());
        assertEquals("TRV-2026-999", r.getCodigoReserva());
        assertEquals(10, r.getIdUsuario());
        assertEquals(2, r.getIdAgencia());
        assertEquals(50, r.getIdTourFecha());
        assertEquals(new BigDecimal("450.00"), r.getTotal());
        assertEquals("CONFIRMADA", r.getEstado());
        assertEquals("Cambio de fecha", r.getMotivoCancelacion());
    }

    @Test
    @DisplayName("Tour: verificación de getters, setters y estado")
    void testTourModel() {
        Tour t = new Tour();
        t.setIdTour(5);
        t.setNombre("Ruta del Salkantay");
        t.setSlug("ruta-del-salkantay");
        t.setPrecioAdulto(new BigDecimal("180.00"));
        t.setPrecioNino(new BigDecimal("90.00"));
        t.setPrecioBebe(BigDecimal.ZERO);
        t.setAceptaBebes(true);
        t.setEstado("PUBLICADO");

        assertEquals(5, t.getIdTour());
        assertEquals("Ruta del Salkantay", t.getNombre());
        assertEquals("ruta-del-salkantay", t.getSlug());
        assertEquals(new BigDecimal("180.00"), t.getPrecioAdulto());
        assertEquals(new BigDecimal("90.00"), t.getPrecioNino());
        assertEquals(BigDecimal.ZERO, t.getPrecioBebe());
        assertTrue(t.isAceptaBebes());
        assertEquals("PUBLICADO", t.getEstado());
    }

    @Test
    @DisplayName("Usuario y Persona: verificación de integridad")
    void testUsuarioYPersonaModel() {
        Persona p = new Persona();
        p.setIdPersona(1);
        p.setNombre("Juan");
        p.setApellidoPaterno("Pérez");
        p.setEmail("juan.perez@travelink.pe");
        p.setTelefono("912345678");

        Usuario u = new Usuario();
        u.setIdUsuario(1);
        u.setNombreUsuario("juanp");
        u.setEstado("ACTIVO");
        u.setPersona(p);

        assertEquals("Juan", u.getPersona().getNombre());
        assertEquals("Pérez", u.getPersona().getApellidoPaterno());
        assertEquals("juan.perez@travelink.pe", u.getPersona().getEmail());
        assertEquals("juanp", u.getNombreUsuario());
    }

    @Test
    @DisplayName("DetalleReserva y Pasajero: verificación de modelo")
    void testDetalleReservaYPasajeroModel() {
        DetalleReserva dr = new DetalleReserva();
        dr.setIdDetalle(1);
        dr.setCantAdultos(2);
        dr.setCantNinos(1);
        dr.setCantBebes(0);
        dr.setSubtotal(new BigDecimal("290.00"));

        Pasajero pas = new Pasajero();
        pas.setIdPasajero(1);
        pas.setNombre("María");
        pas.setApellidoPaterno("Gómez");
        pas.setTipo("ADULTO");
        pas.setNroDocumento("44556677");

        assertEquals(2, dr.getCantAdultos());
        assertEquals(1, dr.getCantNinos());
        assertEquals(0, dr.getCantBebes());
        assertEquals(new BigDecimal("290.00"), dr.getSubtotal());

        assertEquals("María", pas.getNombre());
        assertEquals("ADULTO", pas.getTipo());
        assertEquals("44556677", pas.getNroDocumento());
    }
}
