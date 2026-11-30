-- =====================================================================
-- EcoSense - 04 Stored procedures
-- =====================================================================
USE ecosense;

DROP PROCEDURE IF EXISTS sp_agendar_visita;
DROP PROCEDURE IF EXISTS sp_desativar_dispositivo;
DROP PROCEDURE IF EXISTS sp_reativar_dispositivo;
DROP PROCEDURE IF EXISTS sp_relatorio_regiao;

DELIMITER //

-- Agenda a visita técnica de um pedido (a data não pode estar no passado)
CREATE PROCEDURE sp_agendar_visita(IN p_pedido BIGINT, IN p_data DATE)
BEGIN
  IF p_data < CURRENT_DATE THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A data da visita não pode estar no passado.';
  END IF;
  UPDATE maintenance_requests
     SET status = 'Agendada', scheduled_for = p_data
   WHERE id = p_pedido AND status <> 'Concluída';
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pedido inexistente ou já concluído.';
  END IF;
END//

-- Exclusão lógica: tira o dispositivo das telas sem apagar o histórico
CREATE PROCEDURE sp_desativar_dispositivo(IN p_dispositivo VARCHAR(40))
BEGIN
  UPDATE devices SET active = FALSE WHERE id = p_dispositivo AND active = TRUE;
END//

-- Volta o dispositivo para o monitoramento
CREATE PROCEDURE sp_reativar_dispositivo(IN p_dispositivo VARCHAR(40))
BEGIN
  UPDATE devices SET active = TRUE WHERE id = p_dispositivo AND active = FALSE;
END//

-- Relatório de uma região: dispositivos ativos e situação dos pedidos
CREATE PROCEDURE sp_relatorio_regiao(IN p_regiao VARCHAR(60))
BEGIN
  SELECT d.id, d.name AS dispositivo, d.priority AS prioridade,
         COUNT(r.id) AS pedidos,
         COALESCE(SUM(r.status <> 'Concluída'), 0) AS em_aberto,
         MIN(CASE WHEN r.status IN ('Agendada', 'Em rota') THEN r.scheduled_for END) AS proxima_visita
    FROM devices d
    LEFT JOIN maintenance_requests r ON r.device_id = d.id
   WHERE d.region = p_regiao AND d.active = TRUE
   GROUP BY d.id, d.name, d.priority
   ORDER BY em_aberto DESC, d.name;
END//

DELIMITER ;
