-- =====================================================================
-- EcoSense - 01 Estrutura do banco (DDL)
-- Banco de dados de gestão de manutenção de dispositivos IoT
-- SGBD: MySQL 8 · motor InnoDB · charset utf8mb4
-- Mesma estrutura que a aplicação (Spring Boot + JPA) usa em produção.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS ecosense
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE ecosense;

-- ---------------------------------------------------------------------
-- Usuários do sistema (administradores e clientes)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS app_users (
  id             BIGINT       NOT NULL AUTO_INCREMENT,
  email          VARCHAR(120) NOT NULL,
  name           VARCHAR(80)  NOT NULL,
  password_hash  VARCHAR(100) NOT NULL,
  role           VARCHAR(10)  NOT NULL,
  token_version  INT          NOT NULL DEFAULT 0,
  created_at     DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT pk_app_users PRIMARY KEY (id),
  CONSTRAINT uq_app_users_email UNIQUE (email),
  CONSTRAINT ck_app_users_role CHECK (role IN ('ADMIN', 'USER')),
  CONSTRAINT ck_app_users_token CHECK (token_version >= 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Dispositivos monitorados (sensores e sistemas de energia dos clientes)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS devices (
  id                  VARCHAR(40)  NOT NULL,
  name                VARCHAR(80)  NOT NULL,
  type                VARCHAR(40)  NULL,
  priority            VARCHAR(10)  NULL,
  location            VARCHAR(120) NULL,
  region              VARCHAR(60)  NULL,
  latitude            DOUBLE       NULL,
  longitude           DOUBLE       NULL,
  channel_id          BIGINT       NULL,
  field_battery       VARCHAR(8)   NULL,
  field_consumption   VARCHAR(8)   NULL,
  field_temperature   VARCHAR(8)   NULL,
  field_harvested     VARCHAR(8)   NULL,
  tx_interval         INT          NULL,
  history_chunk_days  INT          NULL,
  battery_voltage_min DOUBLE       NULL,
  battery_voltage_max DOUBLE       NULL,
  consumption_scale   DOUBLE       NULL,
  harvested_scale     DOUBLE       NULL,
  temperature_scale   DOUBLE       NULL,
  harvesting_type     VARCHAR(40)  NULL,
  sun_hours           DOUBLE       NULL,
  position            INT          NULL,
  active              BOOLEAN      NOT NULL DEFAULT TRUE,
  deactivated_at      DATETIME(6)  NULL,
  created_at          DATETIME(6)  NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at          DATETIME(6)  NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT pk_devices PRIMARY KEY (id),
  CONSTRAINT ck_devices_priority  CHECK (priority IS NULL OR priority IN ('Alta', 'Média', 'Baixa')),
  CONSTRAINT ck_devices_latitude  CHECK (latitude  IS NULL OR latitude  BETWEEN -90  AND 90),
  CONSTRAINT ck_devices_longitude CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180),
  CONSTRAINT ck_devices_tx        CHECK (tx_interval IS NULL OR tx_interval BETWEEN 1 AND 1440),
  CONSTRAINT ck_devices_sun       CHECK (sun_hours IS NULL OR sun_hours BETWEEN 0 AND 24),
  CONSTRAINT ck_devices_voltage   CHECK (battery_voltage_min IS NULL OR battery_voltage_max IS NULL
                                         OR battery_voltage_max > battery_voltage_min),
  CONSTRAINT ck_devices_fields    CHECK (
       (field_battery     IS NULL OR field_battery     REGEXP '^(field[1-8]|none)$')
   AND (field_consumption IS NULL OR field_consumption REGEXP '^(field[1-8]|none)$')
   AND (field_temperature IS NULL OR field_temperature REGEXP '^(field[1-8]|none)$')
   AND (field_harvested   IS NULL OR field_harvested   REGEXP '^(field[1-8]|none)$'))
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Pedidos de manutenção (um dispositivo, solicitado por um usuário)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS maintenance_requests (
  id                BIGINT       NOT NULL AUTO_INCREMENT,
  device_id         VARCHAR(40)  NOT NULL,
  requested_by_id   BIGINT       NULL,
  requested_by_name VARCHAR(80)  NULL,
  reason            VARCHAR(100) NOT NULL,
  note              VARCHAR(200) NULL,
  status            VARCHAR(20)  NOT NULL DEFAULT 'Recebida',
  scheduled_for     DATE         NULL,
  created_at        DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  CONSTRAINT pk_maintenance_requests PRIMARY KEY (id),
  CONSTRAINT fk_request_device FOREIGN KEY (device_id)
    REFERENCES devices (id) ON DELETE CASCADE,
  CONSTRAINT fk_request_user FOREIGN KEY (requested_by_id)
    REFERENCES app_users (id) ON DELETE SET NULL,
  CONSTRAINT ck_requests_status CHECK (status IN ('Recebida', 'Agendada', 'Em rota', 'Concluída')),
  CONSTRAINT ck_requests_scheduled CHECK (status <> 'Agendada' OR scheduled_for IS NOT NULL)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Auditoria: histórico de mudanças de status dos pedidos (preenchida por trigger)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS maintenance_status_history (
  id          BIGINT      NOT NULL AUTO_INCREMENT,
  request_id  BIGINT      NOT NULL,
  old_status  VARCHAR(20) NULL,
  new_status  VARCHAR(20) NOT NULL,
  changed_at  DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  changed_by  VARCHAR(100) NULL,
  CONSTRAINT pk_status_history PRIMARY KEY (id),
  CONSTRAINT fk_history_request FOREIGN KEY (request_id)
    REFERENCES maintenance_requests (id) ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- Índices para as consultas mais frequentes
-- ---------------------------------------------------------------------
CREATE INDEX idx_devices_active_position ON devices (active, position);
CREATE INDEX idx_devices_region          ON devices (region);
CREATE INDEX idx_requests_status_date    ON maintenance_requests (status, scheduled_for);
CREATE INDEX idx_requests_created        ON maintenance_requests (created_at);
CREATE INDEX idx_history_request_date    ON maintenance_status_history (request_id, changed_at);
