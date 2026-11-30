# Scripts SQL do EcoSense

Banco de dados MySQL 8 (InnoDB, utf8mb4) que guarda os dispositivos monitorados, os usuários e os pedidos
de manutenção. As leituras dos sensores (bateria, consumo, energia coletada) vêm do ThingSpeak em tempo real.

Execute na ordem:

| Script | Conteúdo |
|---|---|
| `01_schema.sql` | `CREATE DATABASE`, tabelas, chaves primárias e estrangeiras, `NOT NULL`, `UNIQUE`, `CHECK` e índices |
| `02_views.sql` | Views para relatórios: dispositivos ativos, pedidos em aberto, pedidos por região, resumo por dispositivo e agenda de visitas |
| `03_triggers.sql` | Triggers de auditoria (histórico de status) e de regras de negócio (pedido só para dispositivo ativo, data de desativação) |
| `04_procedures.sql` | Procedures: agendar visita, desativar e reativar dispositivo, relatório por região |
| `05_seed.sql` | Dados de teste: 10 dispositivos, 3 usuários e 5 pedidos |
| `06_queries.sql` | Consultas com JOIN, filtros, GROUP BY, HAVING e subconsultas |
| `07_security.sql` | Perfis (roles), usuários, `GRANT` e `REVOKE` |
| `08_backup.sh` | Backup completo (mysqldump), incremental (binlog) e restauração |

```bash
for f in 01_schema 02_views 03_triggers 04_procedures 05_seed 06_queries 07_security; do
  mysql -u root -p --default-character-set=utf8mb4 < $f.sql
done
```

Logins dos dados de teste: `admin@ecosense.local` / `Admin@Demo2026` e os clientes com `Cliente@Demo2026`.
