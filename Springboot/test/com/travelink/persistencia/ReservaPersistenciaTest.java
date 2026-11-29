package com.travelink.persistencia;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.*;

public class ReservaPersistenciaTest {

    @Test
    @DisplayName("formatDesglose: Solo adultos (singular y plural)")
    void testFormatDesgloseSoloAdultos() {
        String singular = ReservaPersistencia.formatDesglose(1, new BigDecimal("45.00"), 0, null, 0, null);
        assertEquals("1 adulto × S/ 45.00", singular);

        String plural = ReservaPersistencia.formatDesglose(3, new BigDecimal("70.50"), 0, null, 0, null);
        assertEquals("3 adultos × S/ 70.50", plural);
    }

    @Test
    @DisplayName("formatDesglose: Adultos y niños combinados")
    void testFormatDesgloseAdultosYNinos() {
        String res1 = ReservaPersistencia.formatDesglose(2, new BigDecimal("50.00"), 1, new BigDecimal("25.00"), 0, null);
        assertEquals("2 adultos × S/ 50.00 + 1 niño × S/ 25.00", res1);

        String res2 = ReservaPersistencia.formatDesglose(1, new BigDecimal("100.00"), 2, new BigDecimal("50.00"), 0, null);
        assertEquals("1 adulto × S/ 100.00 + 2 niños × S/ 50.00", res2);
    }

    @Test
    @DisplayName("formatDesglose: Con bebés gratis (precio cero o null)")
    void testFormatDesgloseBebesGratis() {
        String bebeNull = ReservaPersistencia.formatDesglose(1, new BigDecimal("60.00"), 0, null, 1, null);
        assertEquals("1 adulto × S/ 60.00 + 1 bebé (gratis)", bebeNull);

        String bebeZero = ReservaPersistencia.formatDesglose(2, new BigDecimal("60.00"), 0, null, 2, BigDecimal.ZERO);
        assertEquals("2 adultos × S/ 60.00 + 2 bebés (gratis)", bebeZero);
    }

    @Test
    @DisplayName("formatDesglose: Con bebés que pagan tarifa")
    void testFormatDesgloseBebesConCosto() {
        String bebeUnico = ReservaPersistencia.formatDesglose(1, new BigDecimal("80.00"), 0, null, 1, new BigDecimal("15.00"));
        assertEquals("1 adulto × S/ 80.00 + 1 bebé × S/ 15.00", bebeUnico);

        String bebesVarios = ReservaPersistencia.formatDesglose(2, new BigDecimal("80.00"), 1, new BigDecimal("40.00"), 2, new BigDecimal("15.00"));
        assertEquals("2 adultos × S/ 80.00 + 1 niño × S/ 40.00 + 2 bebés × S/ 15.00", bebesVarios);
    }

    @Test
    @DisplayName("formatDesglose: Sin pasajeros debe devolver default '1 adulto'")
    void testFormatDesgloseSinPasajeros() {
        String defaultDesglose = ReservaPersistencia.formatDesglose(0, null, 0, null, 0, null);
        assertEquals("1 adulto", defaultDesglose);
    }

    @Test
    @DisplayName("formatDesglose: Adultos y niños con precios null deben formatear a 0.00")
    void testFormatDesglosePreciosNull() {
        String res = ReservaPersistencia.formatDesglose(1, null, 1, null, 0, null);
        assertEquals("1 adulto × S/ 0.00 + 1 niño × S/ 0.00", res);
    }
}
