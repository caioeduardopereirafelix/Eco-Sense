-- =====================================================================
-- EcoSense - 07 Segurança: perfis, usuários e permissões (DCL)
-- Troque as senhas antes de usar em produção.
-- =====================================================================
USE ecosense;

-- Perfis (roles) do banco
CREATE ROLE IF NOT EXISTS 'ecosense_aplicacao', 'ecosense_relatorios', 'ecosense_dba';

-- Aplicação: lê e grava os dados do dia a dia, sem alterar a estrutura
GRANT SELECT, INSERT, UPDATE ON ecosense.devices              TO 'ecosense_aplicacao';
GRANT SELECT, INSERT, UPDATE ON ecosense.maintenance_requests TO 'ecosense_aplicacao';
GRANT SELECT, INSERT, UPDATE, DELETE ON ecosense.app_users    TO 'ecosense_aplicacao';
GRANT SELECT ON ecosense.maintenance_status_history           TO 'ecosense_aplicacao';
GRANT EXECUTE ON ecosense.*                                   TO 'ecosense_aplicacao';

-- Relatórios (gestão da manutenção): só leitura, e só pelas views
GRANT SELECT ON ecosense.vw_dispositivos_ativos           TO 'ecosense_relatorios';
GRANT SELECT ON ecosense.vw_pedidos_em_aberto             TO 'ecosense_relatorios';
GRANT SELECT ON ecosense.vw_pedidos_por_regiao            TO 'ecosense_relatorios';
GRANT SELECT ON ecosense.vw_resumo_manutencao_dispositivo TO 'ecosense_relatorios';
GRANT SELECT ON ecosense.vw_agenda_visitas                TO 'ecosense_relatorios';

-- DBA: administração completa do banco ecosense
GRANT ALL PRIVILEGES ON ecosense.* TO 'ecosense_dba';

-- Usuários
CREATE USER IF NOT EXISTS 'ecosense_app'@'%'        IDENTIFIED BY 'TroqueEstaSenha#App1';
CREATE USER IF NOT EXISTS 'ecosense_gestor'@'%'     IDENTIFIED BY 'TroqueEstaSenha#Rel1';
CREATE USER IF NOT EXISTS 'ecosense_admin'@'localhost' IDENTIFIED BY 'TroqueEstaSenha#Dba1';

GRANT 'ecosense_aplicacao'  TO 'ecosense_app'@'%';
GRANT 'ecosense_relatorios' TO 'ecosense_gestor'@'%';
GRANT 'ecosense_dba'        TO 'ecosense_admin'@'localhost';

SET DEFAULT ROLE ALL TO 'ecosense_app'@'%', 'ecosense_gestor'@'%', 'ecosense_admin'@'localhost';

-- Exclusão lógica: a aplicação nunca apaga dispositivos nem pedidos
REVOKE IF EXISTS DELETE ON ecosense.devices              FROM 'ecosense_aplicacao';
REVOKE IF EXISTS DELETE ON ecosense.maintenance_requests FROM 'ecosense_aplicacao';

-- Conferência
SHOW GRANTS FOR 'ecosense_app'@'%' USING 'ecosense_aplicacao';
SHOW GRANTS FOR 'ecosense_gestor'@'%' USING 'ecosense_relatorios';
