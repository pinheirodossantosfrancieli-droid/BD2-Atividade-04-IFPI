-- =====================================================================
-- Atividade-04 · Questão 4 (2,0) – Trigger trg_mov_bi (BEFORE INSERT)
-- Aluno(s): ____________________________________________________________
-- =====================================================================
-- Crie o trigger trg_mov_bi, que dispara ANTES de cada INSERT em
-- movimentacoes e arruma/valida a linha que vai entrar (NEW):
--
--   1. tipo em minúsculo e sem espaços nas pontas: LOWER(TRIM(NEW.tipo));
--   2. o tipo só pode ser 'credito' ou 'debito'  -> senão SIGNAL 'Tipo inválido';
--   3. o valor precisa ser maior que zero         -> senão SIGNAL 'Valor inválido';
--   4. se a descrição vier vazia ou NULL, grave 'Sem descrição'.
--
-- Lembre: no BEFORE INSERT dá para mudar a linha com SET NEW.coluna = ...
-- =====================================================================
USE DBatividade4;

-- --------------------------- SUA RESPOSTA ----------------------------
DROP TRIGGER IF EXISTS trg_mov_bi;
DELIMITER $$
CREATE TRIGGER trg_mov_bi
BEFORE INSERT ON movimentacoes
FOR EACH ROW
BEGIN

  SET NEW.tipo = LOWER(TRIM(NEW.tipo));

    IF NEW.tipo IS NULL OR NEW.tipo NOT IN ('credito', 'debito') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tipo inválido';
    END IF;

    IF NEW.valor IS NULL OR NEW.valor <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Valor inválido';
    END IF;

    IF NEW.descricao IS NULL OR TRIM(NEW.descricao) = '' THEN
        SET NEW.descricao = 'Sem descrição';
    END IF;

END$$

DELIMITER ;

--'@ | Set-Content -Path "$env:USERPROFILE\Desktop\trg_mov_bi.sql" -Encoding UTF8

END $$
DELIMITER ;

-- ------------------------------ TESTES -------------------------------
-- Antes, rode sql/02_voltar_dados_iniciais.sql. Depois, um por vez:
--
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, ' CREDITO ', 50, 'Bônus');
--   -- gravou com tipo 'credito'
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'debito', 20, '');
--   -- gravou com descricao 'Sem descrição'
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'pix', 10, 'Teste');
--   -- ERROR 1644 (45000): Tipo inválido
-- INSERT INTO movimentacoes (id_conta, tipo, valor, descricao) VALUES (1, 'debito', 0, 'Teste');
--   -- ERROR 1644 (45000): Valor inválido
-- SELECT * FROM movimentacoes WHERE id_mov > 6;   -- só as 2 primeiras entraram
--
-- Pergunta: este trigger também vale quando a procedure sacar (Q1)
-- grava uma movimentação? Por quê?
-- Resposta: _Resposta:
-- Sim. O trigger também é executado quando a procedure sacar
-- realiza um INSERT na tabela movimentacoes, pois o trigger
-- é acionado automaticamente antes de qualquer INSERT nessa tabela._____________________________________________________

-- ------------------------- RESULTADO OBTIDO --------------------------
-- Cole aqui (como comentário) o que o MySQL mostrou nos testes,
-- ou salve um print em evidencias/Q4.png
--
---mysql> INSERT INTO movimentacoes(id_conta, tipo, valor, descricao)VALUES (1, ' CREDITO ', 50, 'Bônus');
--Query OK, 1 row affected (0.01 sec)

--> INSERT INTO movimentacoes(id_conta, tipo, valor, descricao)VALUES (1, 'debito', 20, '');
--Query OK, 1 row affected (0.00 sec)

--mysql> INSERT INTO movimentacoes(id_conta, tipo, valor, descricao)VALUES (1, 'pix', 10, 'Teste');
--ERROR 1644 (45000): Tipo inv├ílido
--mysql> INSERT INTO movimentacoes(id_conta, tipo, valor, descricao)VALUES (1, 'debito', 0, 'Teste');
--ERROR 1644 (45000): Valor inv├ílido
--mysql> SELECT * FROM movimentacoes WHERE id_mov > 6;
+--------+----------+---------+--------+-----------------+---------------------+
| id_mov | id_conta | tipo    | valor  | descricao       | data_hora           |
+--------+----------+---------+--------+-----------------+---------------------+
|      7 |        2 | debito  | 150.00 | Saque           | 2026-11-26 20:45:19 |
|      8 |        1 | credito |  15.00 | Rendimento      | 2026-11-26 21:22:22 |
|      9 |        2 | credito |   5.25 | Rendimento      | 2026-11-26 21:22:22 |
|     10 |        3 | credito |   3.00 | Rendimento      | 2026-11-26 21:22:22 |
|     11 |        1 | credito |  15.23 | Rendimento      | 2026-11-26 21:24:27 |
|     12 |        2 | credito |   5.33 | Rendimento      | 2026-11-26 21:24:27 |
|     13 |        3 | credito |   3.05 | Rendimento      | 2026-11-26 21:24:27 |
|     14 |        1 | credito |  50.00 | Bônus           | 2026-11-26 21:34:45 |
|     15 |        1 | debito  |  20.00 | Sem descri├º├úo | 2026-11-26 21:35:11 |
+--------+----------+---------+--------+-----------------+---------------------+
--9 rows in set (0.00 sec)