-- =====================================================================
-- EcoSense - 05 Dados de teste (INSERT)
-- Os 10 dispositivos são canais reais e públicos do ThingSpeak que representam
-- sensores instalados em clientes de exemplo de uma empresa de manutenção.
-- Usuários e pedidos são dados fictícios para teste.
-- Senhas de exemplo (guardadas só como hash BCrypt):
--   admin@ecosense.local  -> Admin@Demo2026
--   clientes              -> Cliente@Demo2026
-- =====================================================================
USE ecosense;

INSERT INTO devices (id, name, type, priority, location, region, latitude, longitude, channel_id, field_battery, field_consumption, field_temperature, field_harvested, tx_interval, history_chunk_days, battery_voltage_min, battery_voltage_max, consumption_scale, harvested_scale, temperature_scale, harvesting_type, sun_hours, position) VALUES
  ('IOT-001', 'Agro Báltico · Sensor de estufa', 'Sensor', 'Alta', 'Agro Báltico – Estufa 2', 'Gdańsk', 54.424526, 18.478837, 2988514, 'field1', 'field2', 'none', 'field4', 1, 2, 3.0, 4.2, -0.001, 0.001, 1.0, 'Solar', NULL, 1),
  ('IOT-002', 'Agro Báltico · Central de sensores', 'Sensor', 'Média', 'Agro Báltico – Galpão de controle', 'Gdańsk', 54.424526, 18.478837, 3124603, 'field2', 'none', 'field6', 'none', 1, 2, NULL, NULL, 1.0, 1.0, 1.0, NULL, NULL, 2),
  ('IOT-003', 'EnerSol Polska · Estação solar 12 V', 'Sistema solar', 'Alta', 'EnerSol Polska – Usina rural', 'Polônia', 49.625, 20.695556, 1279978, 'field1', 'field3', 'field4', 'field2', 1, 5, 12.0, 13.6, 12.8, 12.8, 1.0, 'Solar', NULL, 3),
  ('IOT-004', 'Kanagawa Logística · Estação de clima', 'Sensor', 'Média', 'Kanagawa Logística – Pátio de contêineres', 'Japão', 35.337296, 139.624439, 181889, 'field2', 'field8', 'field3', 'field8', 5, 27, 3.0, 4.2, 0.0038, -0.0038, 1.0, 'Solar', NULL, 4),
  ('IOT-005', 'Condomínio Alpenblick · Solar 14,5 kWp', 'Residência', 'Alta', 'Condomínio Alpenblick – Cobertura', 'Suíça', 47.065859, 8.406011, 107067, 'field2', 'field7', 'none', 'field4', 1, 2, NULL, NULL, 1.0, 1.0, 1.0, 'Solar', NULL, 5),
  ('IOT-006', 'Rancho Lone Star · Banco solar', 'Sistema solar', 'Média', 'Rancho Lone Star – Bombeamento de água', 'EUA', 32.4421, -97.7942, 432856, 'field2', 'field1', 'none', 'field3', 1, 5, 12.0, 13.6, 13.2, 13.2, 1.0, 'Solar', NULL, 6),
  ('IOT-007', 'Cooperativa Pradaria · Estação de energia', 'Sistema solar', 'Baixa', 'Cooperativa Pradaria – Silo central', 'EUA', 42.56, -100.8, 285868, 'field2', 'field3', 'field1', 'field3', 15, 31, 12.0, 13.6, -13.2, 13.2, 1.0, 'Solar', NULL, 7),
  ('IOT-008', 'Agro Báltico · Sensor de umidade', 'Sensor', 'Baixa', 'Agro Báltico – Estufa 5', 'Gdańsk', 54.424526, 18.478837, 3124605, 'field1', 'field2', 'none', 'field4', 1, 31, 3.0, 4.2, -0.001, 0.001, 1.0, 'Solar', NULL, 8),
  ('IOT-009', 'Vinícola Bella Vista · Estação de clima', 'Sensor', 'Média', 'Vinícola Bella Vista – Vinhedo norte', 'Itália', 46.367166, 11.898007, 1085833, 'field1', 'field8', 'field5', 'field6', 5, 31, 11.6, 12.9, -0.0108, 0.0108, 1.0, 'Solar', NULL, 9),
  ('IOT-010', 'Rede Rural Kiwi · Repetidor Wi-Fi', 'Comunicação', 'Média', 'Rede Rural Kiwi – Torre 3', 'Nova Zelândia', -39.276366, 173.921337, 33748, 'field1', 'field2', 'none', 'field2', 15, 31, 11.6, 12.9, -12, 12, 1.0, 'Solar', NULL, 10);

INSERT INTO app_users (email, name, password_hash, role) VALUES
  ('admin@ecosense.local',   'Administrador',                '$2a$10$1e.5wzA8WS2qgIAkIEKltehU8gKtm4LpcVf6ei/GzzokA0TPt9.0.', 'ADMIN'),
  ('marina@agrobaltico.example', 'Marina Costa (Agro Báltico)',  '$2a$10$FyePfzyqo.CzUbDPuGWomuXzAyDYHFsHxvcZdBxBVcdahQbKEpLYy', 'USER'),
  ('rafael@pradaria.example',    'Rafael Lima (Coop. Pradaria)', '$2a$10$FyePfzyqo.CzUbDPuGWomuXzAyDYHFsHxvcZdBxBVcdahQbKEpLYy', 'USER');

INSERT INTO maintenance_requests (device_id, requested_by_id, requested_by_name, reason, note, status, scheduled_for, created_at) VALUES
  ('IOT-008', 2, 'Marina Costa (Agro Báltico)',  'Dispositivo offline', 'Sensor da estufa 5 parou de enviar dados.', 'Recebida', NULL, NOW(6) - INTERVAL 2 DAY),
  ('IOT-001', 2, 'Marina Costa (Agro Báltico)',  'Bateria baixa',       NULL,                                        'Recebida', NULL, NOW(6) - INTERVAL 1 DAY),
  ('IOT-007', 3, 'Rafael Lima (Coop. Pradaria)', 'Bateria baixa',       'Autonomia prevista abaixo de 7 dias.',      'Recebida', NULL, NOW(6) - INTERVAL 5 DAY),
  ('IOT-006', 3, 'Rafael Lima (Coop. Pradaria)', 'Outro problema',      'Painel com sujeira.',                       'Recebida', NULL, NOW(6) - INTERVAL 20 DAY),
  ('IOT-009', 1, 'Administrador',                'Dispositivo offline', NULL,                                        'Recebida', NULL, NOW(6) - INTERVAL 3 DAY);

-- Movimenta alguns pedidos (as triggers registram cada mudança no histórico)
CALL sp_agendar_visita(1, CURRENT_DATE + INTERVAL 3 DAY);
CALL sp_agendar_visita(3, CURRENT_DATE + INTERVAL 7 DAY);
CALL sp_agendar_visita(4, CURRENT_DATE);
UPDATE maintenance_requests SET status = 'Em rota'   WHERE id = 4;
UPDATE maintenance_requests SET status = 'Concluída' WHERE id = 4;
