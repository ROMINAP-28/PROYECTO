package com.travelink.servicio;

import com.travelink.controlador.dto.RegistroTuristaRequest;
import com.travelink.entidades.Persona;
import com.travelink.entidades.Rol;
import com.travelink.entidades.Usuario;
import com.travelink.repositorio.PersonaRepositorio;
import com.travelink.repositorio.RolRepositorio;
import com.travelink.repositorio.UsuarioRepositorio;
import com.travelink.servicio.impl.UsuarioServicioImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Collections;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
public class UsuarioServicioTest {

    @Mock
    private UsuarioRepositorio usuarioRepositorio;

    @Mock
    private PersonaRepositorio personaRepositorio;

    @Mock
    private RolRepositorio rolRepositorio;

    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private UsuarioServicioImpl usuarioServicio;

    private Usuario usuarioPrueba;
    private Persona personaPrueba;

    @BeforeEach
    void setUp() {
        personaPrueba = new Persona();
        personaPrueba.setIdPersona(10);
        personaPrueba.setNombre("Carlos");
        personaPrueba.setApellidoPaterno("Mendoza");
        personaPrueba.setEmail("carlos@travelink.pe");
        personaPrueba.setNroDocumento("71234567");

        usuarioPrueba = new Usuario();
        usuarioPrueba.setIdUsuario(5);
        usuarioPrueba.setNombreUsuario("carlosm");
        usuarioPrueba.setContrasena("$2a$10$encryptedHashPasswordExample123");
        usuarioPrueba.setEstado("ACTIVO");
        usuarioPrueba.setPersona(personaPrueba);
    }

    @Test
    @DisplayName("Debe listar todos los usuarios")
    void testListarTodos() {
        when(usuarioRepositorio.findAll()).thenReturn(Collections.singletonList(usuarioPrueba));
        List<Usuario> lista = usuarioServicio.listarTodos();
        assertNotNull(lista);
        assertEquals(1, lista.size());
        assertEquals("carlosm", lista.get(0).getNombreUsuario());
    }

    @Test
    @DisplayName("Debe buscar usuario por ID")
    void testBuscarPorId() {
        when(usuarioRepositorio.findById(5)).thenReturn(Optional.of(usuarioPrueba));
        Optional<Usuario> usuario = usuarioServicio.buscarPorId(5);
        assertTrue(usuario.isPresent());
        assertEquals(5, usuario.get().getIdUsuario());
    }

    @Test
    @DisplayName("Debe buscar usuario por login válido")
    void testBuscarPorLogin() {
        when(usuarioRepositorio.buscarPorCorreoOUsuario("carlosm")).thenReturn(Optional.of(usuarioPrueba));
        Optional<Usuario> usuario = usuarioServicio.buscarPorLogin("carlosm");
        assertTrue(usuario.isPresent());
        assertEquals("carlosm", usuario.get().getNombreUsuario());
    }

    @Test
    @DisplayName("Buscar login nulo o vacío debe retornar vacío")
    void testBuscarPorLoginVacio() {
        assertTrue(usuarioServicio.buscarPorLogin(null).isEmpty());
        assertTrue(usuarioServicio.buscarPorLogin("   ").isEmpty());
    }

    @Test
    @DisplayName("Verificar contraseña válida con BCrypt")
    void testVerificarContrasenaBcrypt() {
        when(passwordEncoder.matches("miPassword123", "$2a$10$hashValido")).thenReturn(true);
        boolean esValida = usuarioServicio.verificarContrasena("miPassword123", "$2a$10$hashValido");
        assertTrue(esValida);
    }

    @Test
    @DisplayName("Verificar contraseña inválida")
    void testVerificarContrasenaInvalida() {
        when(passwordEncoder.matches("passwordErronea", "$2a$10$hashValido")).thenReturn(false);
        boolean esValida = usuarioServicio.verificarContrasena("passwordErronea", "$2a$10$hashValido");
        assertFalse(esValida);
    }

    @Test
    @DisplayName("Verificar contraseñas de desarrollo (fallback)")
    void testVerificarContrasenaFallbackDev() {
        assertTrue(usuarioServicio.verificarContrasena("123456", "otraCosaSinBcrypt"));
        assertTrue(usuarioServicio.verificarContrasena("admin", "cualquierHash"));
        assertFalse(usuarioServicio.verificarContrasena(null, "hash"));
    }

    @Test
    @DisplayName("Debe registrar un turista nuevo correctamente")
    void testRegistrarTurista() {
        RegistroTuristaRequest req = new RegistroTuristaRequest();
        req.setNombre("Ana");
        req.setApellidoPaterno("Torres");
        req.setApellidoMaterno("Rios");
        req.setCorreo("ana.torres@gmail.com");
        req.setTelefono("987654321");
        req.setNroDocumento("45678901");
        req.setNombreUsuario("anatorres");
        req.setContrasena("claveSegura123");

        when(personaRepositorio.save(any(Persona.class))).thenReturn(personaPrueba);
        when(rolRepositorio.findById(1)).thenReturn(Optional.of(new Rol(1, "ROLE_TURISTA")));
        when(passwordEncoder.encode("claveSegura123")).thenReturn("$2a$10$claveHasheadaBCrypt");
        when(usuarioRepositorio.save(any(Usuario.class))).thenAnswer(i -> i.getArgument(0));

        Usuario registrado = usuarioServicio.registrarTurista(req);
        assertNotNull(registrado);
        assertEquals("anatorres", registrado.getNombreUsuario());
        assertEquals("ACTIVO", registrado.getEstado());
        verify(personaRepositorio, times(1)).save(any(Persona.class));
        verify(usuarioRepositorio, times(1)).save(any(Usuario.class));
    }
}
