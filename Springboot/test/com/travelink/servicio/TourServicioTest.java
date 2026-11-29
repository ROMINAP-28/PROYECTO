package com.travelink.servicio;

import com.travelink.entidades.Tour;
import com.travelink.entidades.TourFecha;
import com.travelink.repositorio.TourFechaRepositorio;
import com.travelink.repositorio.TourRepositorio;
import com.travelink.servicio.impl.TourServicioImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.Collections;
import java.util.Date;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class TourServicioTest {

    @Mock
    private TourRepositorio tourRepositorio;

    @Mock
    private TourFechaRepositorio tourFechaRepositorio;

    @InjectMocks
    private TourServicioImpl tourServicio;

    private Tour tourPrueba;
    private TourFecha fechaPrueba;

    @BeforeEach
    void setUp() {
        tourPrueba = new Tour();
        tourPrueba.setIdTour(1);
        tourPrueba.setNombre("Tour Machu Picchu Full Day");
        tourPrueba.setSlug("machu-picchu-full-day");
        tourPrueba.setEstado("ACTIVO");
        tourPrueba.setIdAgencia(3);
        tourPrueba.setPrecioAdulto(new BigDecimal("250.00"));

        fechaPrueba = new TourFecha();
        fechaPrueba.setIdTourFecha(10);
        fechaPrueba.setIdTour(1);
        fechaPrueba.setFecha(new Date());
        fechaPrueba.setCupoDisponible(20);
    }

    @Test
    @DisplayName("Debe listar todos los tours")
    void testListarTodos() {
        when(tourRepositorio.findAll()).thenReturn(Collections.singletonList(tourPrueba));
        List<Tour> tours = tourServicio.listarTodos();
        assertNotNull(tours);
        assertEquals(1, tours.size());
        assertEquals("Tour Machu Picchu Full Day", tours.get(0).getNombre());
    }

    @Test
    @DisplayName("Debe listar tours por estado")
    void testListarPorEstado() {
        when(tourRepositorio.findByEstado("ACTIVO")).thenReturn(Collections.singletonList(tourPrueba));
        List<Tour> tours = tourServicio.listarPorEstado("ACTIVO");
        assertEquals(1, tours.size());
        assertEquals("ACTIVO", tours.get(0).getEstado());
    }

    @Test
    @DisplayName("Debe buscar tour por ID")
    void testBuscarPorId() {
        when(tourRepositorio.findById(1)).thenReturn(Optional.of(tourPrueba));
        Optional<Tour> tour = tourServicio.buscarPorId(1);
        assertTrue(tour.isPresent());
        assertEquals(1, tour.get().getIdTour());
    }

    @Test
    @DisplayName("Debe buscar tour por slug")
    void testBuscarPorSlug() {
        when(tourRepositorio.findBySlug("machu-picchu-full-day")).thenReturn(Optional.of(tourPrueba));
        Optional<Tour> tour = tourServicio.buscarPorSlug("machu-picchu-full-day");
        assertTrue(tour.isPresent());
        assertEquals("machu-picchu-full-day", tour.get().getSlug());
    }

    @Test
    @DisplayName("Debe listar tours por ID de agencia")
    void testListarPorAgencia() {
        when(tourRepositorio.findByIdAgencia(3)).thenReturn(Collections.singletonList(tourPrueba));
        List<Tour> tours = tourServicio.listarPorAgencia(3);
        assertEquals(1, tours.size());
        assertEquals(3, tours.get(0).getIdAgencia());
    }

    @Test
    @DisplayName("Debe guardar un tour")
    void testGuardarTour() {
        when(tourRepositorio.save(any(Tour.class))).thenReturn(tourPrueba);
        Tour guardado = tourServicio.guardar(tourPrueba);
        assertNotNull(guardado);
        assertEquals("Tour Machu Picchu Full Day", guardado.getNombre());
        verify(tourRepositorio, times(1)).save(tourPrueba);
    }

    @Test
    @DisplayName("Debe eliminar un tour por ID")
    void testEliminarTour() {
        doNothing().when(tourRepositorio).deleteById(1);
        tourServicio.eliminar(1);
        verify(tourRepositorio, times(1)).deleteById(1);
    }

    @Test
    @DisplayName("Debe listar fechas por tour")
    void testListarFechasPorTour() {
        when(tourFechaRepositorio.findByIdTourOrderByFechaAsc(1)).thenReturn(Collections.singletonList(fechaPrueba));
        List<TourFecha> fechas = tourServicio.listarFechasPorTour(1);
        assertEquals(1, fechas.size());
        assertEquals(20, fechas.get(0).getCupoDisponible());
    }

    @Test
    @DisplayName("Debe guardar una fecha de tour")
    void testGuardarFecha() {
        when(tourFechaRepositorio.save(any(TourFecha.class))).thenReturn(fechaPrueba);
        TourFecha guardada = tourServicio.guardarFecha(fechaPrueba);
        assertNotNull(guardada);
        assertEquals(10, guardada.getIdTourFecha());
    }
}
