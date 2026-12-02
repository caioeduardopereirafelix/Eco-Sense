package br.com.ecosense.security;

import br.com.ecosense.persistence.UserEntity;

public record AuthUser(long id, String email, String name, String role) {

    public static final String DEMO_USER_EMAIL = "demo.cliente@ecosense.local";
    public static final String DEMO_ADMIN_EMAIL = "demo.admin@ecosense.local";

    public boolean isAdmin() {
        return UserEntity.ADMIN.equals(role);
    }

    public boolean isDemo() {
        return isDemoEmail(email);
    }

    public static boolean isDemoEmail(String email) {
        return DEMO_USER_EMAIL.equalsIgnoreCase(email) || DEMO_ADMIN_EMAIL.equalsIgnoreCase(email);
    }

    static AuthUser of(UserEntity e) {
        return new AuthUser(e.getId(), e.getEmail(), e.getName(), e.getRole());
    }
}
