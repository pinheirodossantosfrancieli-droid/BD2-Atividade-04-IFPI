-- =====================================================================
-- Atividade-04 · Questão 1 (2,0) – Procedure sacar
-- Aluno(s): ____________________________________________________________
-- =====================================================================
-- Crie a procedure  sacar(IN p_conta INT, IN p_valor DECIMAL(10,2))
-- que faz um saque na conta p_conta.
--
-- Antes de sacar, verifique (nesta ordem) e, se algo estiver errado,
-- pare com  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '...':
--   1. p_valor precisa ser maior que zero  -> 'Valor inválido'
--   2. a conta precisa existir              -> 'Conta não encontrada'
--   3. a conta precisa estar 'ATIVA'        -> 'Conta bloqueada'
--   4. o saldo precisa ser >= p_valor       -> 'Saldo insuficiente'
-- Se estiver tudo certo:
--   * diminua o saldo da conta (UPDATE);
--   * registre em movimentacoes: (p_conta, 'debito', p_valor, 'Saque').
--
-- Dica: guarde o saldo e o status numa variável:
--   SELECT saldo, status INTO v_saldo, v_status FROM contas WHERE ...;
--   Se a conta não existir, as variáveis ficam NULL.
-- =====================================================================
USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------
DROP PROCEDURE IF EXISTS sacar;
DELIMITER $$
CREATE PROCEDURE sacar(IN p_conta INT, IN p_valor DECIMAL(10,2))
BEGIN
  DECLARE v_saldo  DECIMAL(10,2);
  DECLARE v_status VARCHAR(10);

  -- escreva aqui


  -- 1. Verificar se o valor é maior que zero
  IF p_valor <= 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Valor inválido';
  END IF;

  -- 2. Buscar saldo e status da conta
  SELECT saldo, status
  INTO v_saldo, v_status
  FROM contas
  WHERE id_conta = p_conta;

  -- Verificar se a conta existe
  IF v_saldo IS NULL THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Conta não encontrada';
  END IF;

  -- 3. Verificar se a conta está ativa
  IF v_status <> 'ATIVA' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Conta bloqueada';
  END IF;

  -- 4. Verificar se existe saldo suficiente
  IF v_saldo < p_valor THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Saldo insuficiente';
  END IF;

  -- Realizar o saque
  UPDATE contas
  SET saldo = saldo - p_valor
  WHERE id_conta = p_conta;

  -- Registrar a movimentação
  INSERT INTO movimentacoes
    (id_conta, tipo, valor, descricao)
  VALUES
    (p_conta, 'debito', p_valor, 'Saque');


-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql. Depois, um teste por vez:
--
-- CALL sacar(2, 150);
-- SELECT * FROM contas WHERE id_conta = 2;          -- Bruno: 350.00
-- SELECT * FROM movimentacoes WHERE id_conta = 2;   -- nova linha: debito 150.00 Saque
--
-- CALL sacar(1, 0);       -- ERROR 1644 (45000): Valor inválido
-- CALL sacar(9, 10);      -- ERROR 1644 (45000): Conta não encontrada
-- CALL sacar(5, 10);      -- ERROR 1644 (45000): Conta bloqueada
-- CALL sacar(3, 500);     -- ERROR 1644 (45000): Saldo insuficiente

-- ------------------------- RESULTADO OBTIDO --------------------------
-- Cole aqui (como comentário) o que o MySQL mostrou nos testes,
-- ou salve um print em evidencias/Q1.png
--
----
--mysql> DELIMITER ;
--mysql> SHOW PROCEDURE STATUS WHERE Db = 'dbatividade4';
--+--------------+-------+-----------+----------------+---------------------+---------------------+---------------+-------------+----------------------+----------------------+--------------------+
--| Db           | Name  | Type      | Definer        | Modified            | Created             | Security_type | Comment | character_set_client | collation_connection | Database Collation |
--+--------------+-------+-----------+----------------+---------------------+---------------------+---------------+---------+----------------------+----------------------+--------------------+
--| dbatividade4 | sacar | PROCEDURE | root@localhost | 2026-11-26 20:43:47 | 2026-11-26 20:43:47 | DEFINER       |         | cp850                | cp850_general_ci     | utf8mb4_general_ci |
--+--------------+-------+-----------+----------------+---------------------+---------------------+---------------+---------+----------------------+----------------------+--------------------+
--1 row in set (0.01 sec)

--mysql> SOURCE C:/Users/FRANCIELI/Desktop/BD2-Atividade-04/sql/02_voltar_dados_iniciais.sql
Database changed
Query OK, 0 rows affected (0.00 sec)

Query OK, 0 rows affected (0.01 sec)

Query OK, 0 rows affected (0.01 sec)

Query OK, 0 rows affected (0.01 sec)

Query OK, 0 rows affected (0.00 sec)

Query OK, 5 rows affected (0.00 sec)
Records: 5  Duplicates: 0  Warnings: 0

Query OK, 6 rows affected (0.00 sec)
Records: 6  Duplicates: 0  Warnings: 0

+----------+---------+---------+-----------+
| id_conta | titular | saldo   | status    |
+----------+---------+---------+-----------+
|        1 | Ana     | 1000.00 | ATIVA     |
|        2 | Bruno   |  500.00 | ATIVA     |
|        3 | Carla   |  200.00 | ATIVA     |
|        4 | Diego   |    0.00 | ATIVA     |
|        5 | Elisa   |  300.00 | BLOQUEADA |
+----------+---------+---------+-----------+
5 rows in set (0.00 sec)

mysql> CALL sacar(2, 150);
Query OK, 1 row affected (0.02 sec)

mysql> SELECT * FROM contas WHERE id_conta = 2;
+----------+---------+--------+--------+
| id_conta | titular | saldo  | status |
+----------+---------+--------+--------+
|        2 | Bruno   | 350.00 | ATIVA  |
+----------+---------+--------+--------+
1 row in set (0.00 sec)

mysql> SELECT * FROM movimentacoes WHERE id_conta = 2;
+--------+----------+---------+--------+-------------------+---------------------+
| id_mov | id_conta | tipo    | valor  | descricao         | data_hora           |
+--------+----------+---------+--------+-------------------+---------------------+
|      2 |        2 | credito | 600.00 | Dep├│sito inicial | 2026-11-02 09:10:00 |
|      3 |        2 | debito  | 100.00 | Saque             | 2026-11-05 14:30:00 |
|      7 |        2 | debito  | 150.00 | Saque             | 2026-11-26 20:45:19 |
+--------+----------+---------+--------+-------------------+---------------------+
3 rows in set (0.00 sec)

mysql> SELECT * FROM contas WHERE id_conta = 2;
+----------+---------+--------+--------+
| id_conta | titular | saldo  | status |
+----------+---------+--------+--------+
|        2 | Bruno   | 350.00 | ATIVA  |
+----------+---------+--------+--------+
1 row in set (0.00 sec)

mysql> CALL sacar(1, 0);
ERROR 1644 (45000): Valor inválido
mysql> CALL sacar(9, 10);
ERROR 1644 (45000): Conta não encontrada
mysql> CALL sacar(5, 10);
ERROR 1644 (45000): Conta bloqueada
mysql> CALL sacar(3, 500);
ERROR 1644 (45000): Saldo insuficiente
--mysql>

