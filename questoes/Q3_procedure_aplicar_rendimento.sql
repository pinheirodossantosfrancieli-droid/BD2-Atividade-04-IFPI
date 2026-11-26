-- =====================================================================
-- Atividade-04 · Questão 3 (2,0) – Procedure aplicar_rendimento (transação)
-- Aluno(s): ____________________________________________________________
-- =====================================================================
-- Crie a procedure
--   aplicar_rendimento(IN p_taxa DECIMAL(5,2), OUT p_qtd INT)
-- que paga o rendimento do mês (p_taxa %) para as contas 'ATIVA' com
-- saldo maior que zero.
--
--   * se p_taxa <= 0 -> SIGNAL 'Taxa inválida'
--   * para cada conta que recebe:
--       rendimento = ROUND(saldo * p_taxa / 100, 2)
--       - o saldo aumenta o valor do rendimento;
--       - registre em movimentacoes: (conta, 'credito', rendimento, 'Rendimento');
--   * p_qtd = quantas contas receberam rendimento;
--   * tudo numa TRANSAÇÃO: se der erro no meio, nenhuma conta recebe
--     (EXIT HANDLER FOR SQLEXCEPTION com ROLLBACK e RESIGNAL).
--
-- Dicas: pode usar um laço WHILE (de conta em conta) ou dois comandos
-- que tratam várias linhas: INSERT INTO ... SELECT ... e UPDATE.
-- Cuidado com a ORDEM: o rendimento é calculado sobre o saldo ANTIGO.
-- ROW_COUNT() devolve quantas linhas o último comando afetou.
-- =====================================================================
USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------
DROP PROCEDURE IF EXISTS aplicar_rendimento;
DELIMITER $$
CREATE PROCEDURE aplicar_rendimento(IN p_taxa DECIMAL(5,2), OUT p_qtd INT)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  -- escreva aqui (validação, START TRANSACTION, ..., COMMIT)

END $$
DELIMITER ;

-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql. Depois:
--
-- CALL aplicar_rendimento(1.5, @q);  SELECT @q;       -- 3
-- SELECT id_conta, titular, saldo FROM contas;
--   -- Ana 1015.00 · Bruno 507.50 · Carla 203.00 · Diego 0.00 · Elisa 300.00
-- SELECT * FROM movimentacoes WHERE descricao = 'Rendimento';
--   -- 3 linhas: 15.00 (Ana) · 7.50 (Bruno) · 3.00 (Carla)
--
-- CALL aplicar_rendimento(0, @q);   -- ERROR 1644 (45000): Taxa inválida
--
-- Pergunta: por que Diego e Elisa não receberam nada?
-- Resposta: ______________________________________________________
-- Resposta: _(__Diego não recebeu rendimento porque possui saldo igual a zero. Elisa não recebeu porque sua conta não está com status ATIVA. A procedure considera apenas contas ativas com saldo maior que zero.)___________________________________________________

-- ------------------------- RESULTADO OBTIDO --------------------------
-- Cole aqui (como comentário) o que o MySQL mostrou nos testes,
-- ou salve um print em evidencias/Q3.png
--mysql> DESCRIBE contas;
+----------+------------------------+------+-----+---------+----------------+
--| Field    | Type                   | Null | Key | Default | Extra          |
+----------+------------------------+------+-----+---------+----------------+
| id_conta | int(11)                | NO   | PRI | NULL    | auto_increment |
| titular  | varchar(50)            | NO   |     | NULL    |                |
| saldo    | decimal(10,2) unsigned | NO   |     | 0.00    |                |
| status   | varchar(10)            | NO   |     | ATIVA   |                |
+----------+------------------------+------+-----+---------+----------------+
4 rows in set (0.00 sec)

mysql> DESCRIBE movimentacoes;
+-----------+---------------+------+-----+-------------------+----------------+
| Field     | Type          | Null | Key | Default           | Extra          |
+-----------+---------------+------+-----+-------------------+----------------+
| id_mov    | int(11)       | NO   | PRI | NULL              | auto_increment |
| id_conta  | int(11)       | NO   | MUL | NULL              |                |
| tipo      | varchar(10)   | NO   |     | NULL              |                |
| valor     | decimal(10,2) | NO   |     | NULL              |                |
| descricao | varchar(40)   | YES  |     | NULL              |                |
| data_hora | datetime      | YES  |     | CURRENT_TIMESTAMP |                |
+-----------+---------------+------+-----+-------------------+----------------+
6 rows in set (0.00 sec)

mysql> SOURCE C:/Users/FRANCIELI/Desktop/aplicar_rendimento.sql
Database changed
Query OK, 0 rows affected, 1 warning (0.00 sec)

Query OK, 0 rows affected (0.00 sec)

mysql> CALL aplicar_rendimento(1.5, @q);SELECT @q;
Query OK, 0 rows affected (0.01 sec)

+------+
| @q   |
+------+
|    3 |
+------+
1 row in set (0.00 sec)

mysql> SELECT id_conta, titular, saldo FROM contas;
+----------+---------+---------+
| id_conta | titular | saldo   |
+----------+---------+---------+
|        1 | Ana     | 1015.00 |
|        2 | Bruno   |  355.25 |
|        3 | Carla   |  203.00 |
|        4 | Diego   |    0.00 |
|        5 | Elisa   |  300.00 |
+----------+---------+---------+
5 rows in set (0.00 sec)

mysql> SELECT * FROM movimentacoesWHERE descricao = 'Rendimento';
ERROR 1064 (42000): You have an error in your SQL syntax; check the manual that corresponds to your MySQL server version for the right syntax to use near '= 'Rendimento'' at line 1
mysql> CALL aplicar_rendimento(0, @q);
ERROR 1644 (45000): Taxa inv├ílida
mysql> SELECT * FROM movimentacoes WHERE descricao = 'Rendimento';
+--------+----------+---------+-------+------------+---------------------+
| id_mov | id_conta | tipo    | valor | descricao  | data_hora           |
+--------+----------+---------+-------+------------+---------------------+
|      8 |        1 | credito | 15.00 | Rendimento | 2026-11-26 21:22:22 |
|      9 |        2 | credito |  5.25 | Rendimento | 2026-11-26 21:22:22 |
|     10 |        3 | credito |  3.00 | Rendimento | 2026-11-26 21:22:22 |
+--------+----------+---------+-------+------------+---------------------+
3 rows in set (0.00 sec)

mysql> CALL aplicar_rendimento(0, @q);
ERROR 1644 (45000): Taxa inv├ílida
mysql> CALL aplicar_rendimento(1.5, @q);SELECT @q;
Query OK, 0 rows affected (0.01 sec)

+------+
| @q   |
+------+
|    3 |
+------+
1 row in set (0.00 sec)

mysql>




















