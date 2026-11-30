-- =====================================================================
-- EcoSense - 06 Consultas (JOINs, filtros, agrupamentos e subconsultas)
-- =====================================================================
USE ecosense;

-- 1. Pedidos com o dispositivo, a região e quem pediu (JOIN + LEFT JOIN)
SELECT r.id, d.name AS dispositivo, d.region AS regiao, r.reason AS motivo, r.status,
       r.scheduled_for AS visita, COALESCE(u.name, r.requested_by_name) AS solicitante
FROM maintenance_requests r
JOIN devices d        ON d.id = r.device_id
LEFT JOIN app_users u ON u.id = r.requested_by_id
ORDER BY r.created_at DESC;

-- 2. Pedidos em aberto de prioridade alta (filtro em duas tabelas)
SELECT r.id, d.name, d.priority, r.reason, r.status
FROM maintenance_requests r
JOIN devices d ON d.id = r.device_id
WHERE r.status <> 'Concluída' AND d.priority = 'Alta';

-- 3. Quantidade de pedidos por status (GROUP BY)
SELECT status, COUNT(*) AS total
FROM maintenance_requests
GROUP BY status
ORDER BY total DESC;

-- 4. Regiões com mais de um pedido em aberto (GROUP BY + HAVING)
SELECT d.region, COUNT(*) AS em_aberto
FROM maintenance_requests r
JOIN devices d ON d.id = r.device_id
WHERE r.status <> 'Concluída'
GROUP BY d.region
HAVING COUNT(*) > 1;

-- 5. Dispositivos ativos que nunca tiveram pedido (subconsulta com NOT EXISTS)
SELECT d.id, d.name, d.region
FROM devices d
WHERE d.active = TRUE
  AND NOT EXISTS (SELECT 1 FROM maintenance_requests r WHERE r.device_id = d.id);

-- 6. Cliente que mais abriu pedidos (subconsulta no FROM)
SELECT solicitante, total
FROM (SELECT COALESCE(u.name, r.requested_by_name) AS solicitante, COUNT(*) AS total
        FROM maintenance_requests r
        LEFT JOIN app_users u ON u.id = r.requested_by_id
       GROUP BY COALESCE(u.name, r.requested_by_name)) AS por_cliente
ORDER BY total DESC
LIMIT 1;

-- 7. Tempo médio, em dias, entre a abertura do pedido e a visita agendada
SELECT ROUND(AVG(DATEDIFF(r.scheduled_for, DATE(r.created_at))), 1) AS dias_ate_visita
FROM maintenance_requests r
WHERE r.scheduled_for IS NOT NULL;

-- 8. Histórico de status de um pedido (tabela de auditoria preenchida por trigger)
SELECT h.request_id, h.old_status, h.new_status, h.changed_at, h.changed_by
FROM maintenance_status_history h
WHERE h.request_id = 4
ORDER BY h.changed_at, h.id;

-- 9. Dispositivos acima da média de pedidos (subconsulta escalar)
SELECT d.name, COUNT(r.id) AS pedidos
FROM devices d
JOIN maintenance_requests r ON r.device_id = d.id
GROUP BY d.id, d.name
HAVING COUNT(r.id) > (SELECT COUNT(*) / COUNT(DISTINCT device_id) FROM maintenance_requests);

-- 10. Uso das views e da procedure de relatório
SELECT * FROM vw_pedidos_em_aberto;
SELECT * FROM vw_agenda_visitas;
SELECT * FROM vw_resumo_manutencao_dispositivo;
CALL sp_relatorio_regiao('Gdańsk');
