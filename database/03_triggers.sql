-- =====================================================================
-- EcoSense - 03 Triggers (auditoria e regras de negócio)
-- =====================================================================
USE ecosense;

DROP TRIGGER IF EXISTS trg_requests_bi_valida_dispositivo;
DROP TRIGGER IF EXISTS trg_requests_ai_historico;
DROP TRIGGER IF EXISTS trg_requests_au_historico;
DROP TRIGGER IF EXISTS trg_devices_bu_desativacao;

DELIMITER //

-- Regra: não aceitar pedido de manutenção para dispositivo desativado
CREATE TRIGGER trg_requests_bi_valida_dispositivo
BEFORE INSERT ON maintenance_requests
FOR EACH ROW
BEGIN
  IF (SELECT active FROM devices WHERE id = NEW.device_id) = FALSE THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Dispositivo desativado: reative-o antes de abrir um pedido.';
  END IF;
END//

-- Auditoria: registra o status inicial de cada pedido
CREATE TRIGGER trg_requests_ai_historico
AFTER INSERT ON maintenance_requests
FOR EACH ROW
BEGIN
  INSERT INTO maintenance_status_history (request_id, old_status, new_status, changed_by)
  VALUES (NEW.id, NULL, NEW.status, CURRENT_USER());
END//

-- Auditoria: registra toda mudança de status de um pedido
CREATE TRIGGER trg_requests_au_historico
AFTER UPDATE ON maintenance_requests
FOR EACH ROW
BEGIN
  IF NOT (OLD.status <=> NEW.status) THEN
    INSERT INTO maintenance_status_history (request_id, old_status, new_status, changed_by)
    VALUES (NEW.id, OLD.status, NEW.status, CURRENT_USER());
  END IF;
END//

-- Exclusão lógica: preenche a data de desativação e a limpa ao reativar
CREATE TRIGGER trg_devices_bu_desativacao
BEFORE UPDATE ON devices
FOR EACH ROW
BEGIN
  IF OLD.active = TRUE AND NEW.active = FALSE AND NEW.deactivated_at IS NULL THEN
    SET NEW.deactivated_at = CURRENT_TIMESTAMP(6);
  ELSEIF OLD.active = FALSE AND NEW.active = TRUE THEN
    SET NEW.deactivated_at = NULL;
  END IF;
  SET NEW.updated_at = CURRENT_TIMESTAMP(6);
END//

DELIMITER ;
