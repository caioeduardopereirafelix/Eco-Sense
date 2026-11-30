-- =====================================================================
-- EcoSense - 02 Views para relatórios
-- =====================================================================
USE ecosense;

-- Dispositivos em operação, na ordem exibida no painel
CREATE OR REPLACE VIEW vw_dispositivos_ativos AS
SELECT d.id, d.name AS dispositivo, d.type AS tipo, d.priority AS prioridade,
       d.location AS local, d.region AS regiao, d.channel_id AS canal_thingspeak
FROM devices d
WHERE d.active = TRUE
ORDER BY d.position, d.id;

-- Pedidos ainda não concluídos, com o dispositivo e quem pediu
CREATE OR REPLACE VIEW vw_pedidos_em_aberto AS
SELECT r.id AS pedido, d.id AS dispositivo_id, d.name AS dispositivo, d.region AS regiao,
       d.priority AS prioridade, r.reason AS motivo, r.status, r.scheduled_for AS visita,
       COALESCE(u.name, r.requested_by_name) AS solicitante, r.created_at AS aberto_em
FROM maintenance_requests r
JOIN devices d        ON d.id = r.device_id
LEFT JOIN app_users u ON u.id = r.requested_by_id
WHERE r.status <> 'Concluída';

-- Quantidade de pedidos por região e status (painel de gestão da manutenção)
CREATE OR REPLACE VIEW vw_pedidos_por_regiao AS
SELECT COALESCE(d.region, 'Sem região') AS regiao, r.status, COUNT(*) AS total
FROM maintenance_requests r
JOIN devices d ON d.id = r.device_id
GROUP BY COALESCE(d.region, 'Sem região'), r.status;

-- Resumo de manutenção por dispositivo (inclui os que nunca tiveram pedido)
CREATE OR REPLACE VIEW vw_resumo_manutencao_dispositivo AS
SELECT d.id, d.name AS dispositivo, d.active AS ativo,
       COUNT(r.id) AS total_pedidos,
       COALESCE(SUM(r.status <> 'Concluída'), 0) AS pedidos_abertos,
       MAX(CASE WHEN r.status = 'Concluída' THEN r.scheduled_for END) AS ultima_visita_concluida
FROM devices d
LEFT JOIN maintenance_requests r ON r.device_id = d.id
GROUP BY d.id, d.name, d.active;

-- Visitas agendadas para os próximos 21 dias (agenda da equipe técnica)
CREATE OR REPLACE VIEW vw_agenda_visitas AS
SELECT r.scheduled_for AS data_visita, d.region AS regiao, d.name AS dispositivo,
       d.location AS local, r.reason AS motivo, r.id AS pedido
FROM maintenance_requests r
JOIN devices d ON d.id = r.device_id
WHERE r.status IN ('Agendada', 'Em rota')
  AND r.scheduled_for BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL 21 DAY
ORDER BY r.scheduled_for, d.region;
