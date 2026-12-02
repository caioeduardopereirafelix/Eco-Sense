package br.com.ecosense.security;

import java.io.IOException;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.filter.OncePerRequestFilter;

import com.fasterxml.jackson.databind.ObjectMapper;

/** Contas de demonstração (QR Code) navegam por tudo, mas não alteram cadastros, usuários nem senhas. */
class DemoGuard extends OncePerRequestFilter {

    private final ObjectMapper json;

    DemoGuard(ObjectMapper json) {
        this.json = json;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest req, HttpServletResponse res, FilterChain chain)
            throws ServletException, IOException {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof AuthUser user && user.isDemo() && blocked(req)) {
            SecurityConfig.error(res, json, HttpServletResponse.SC_FORBIDDEN,
                    "Indisponível no modo demonstração.");
            return;
        }
        chain.doFilter(req, res);
    }

    static boolean blocked(HttpServletRequest req) {
        String method = req.getMethod();
        if ("GET".equals(method) || "HEAD".equals(method) || "OPTIONS".equals(method)) return false;
        String path = req.getRequestURI().substring(req.getContextPath().length());
        return path.startsWith("/api/users") || path.startsWith("/api/devices") || path.startsWith("/api/me");
    }
}
