--Questao1
USE DBatividade4;
DROP PROCEDURE IF EXISTS sacar;
DELIMITER $$CREATE PROCEDURE sacar(    
    IN p_conta INT,  
     IN p_valor DECIMAL(10,2)
     )
     BEGIN   
      DECLARE v_saldo DECIMAL(10,2);  
        DECLARE v_status VARCHAR(10);    -- 1. Validar valor  
          IF p_valor IS NULL OR p_valor <= 0 THEN        SIGNAL SQLSTATE '45000'        SET MESSAGE_TEXT = 'Valor inválido';    END IF;    -- 2. Buscar conta
              SELECT saldo, status    INTO v_saldo, v_status    FROM contas    WHERE id_conta = p_conta;    -- 3. Validar existência 
                 IF v_saldo IS NULL THEN        SIGNAL SQLSTATE '45000'        SET MESSAGE_TEXT = 'Conta não encontrada';    END IF;    -- 4. Validar status 
                    IF v_status <> 'ATIVA' THEN        SIGNAL SQLSTATE '45000'        SET MESSAGE_TEXT = 'Conta bloqueada';    END IF;    -- 5. Validar saldo 
                       IF v_saldo < p_valor THEN        SIGNAL SQLSTATE '45000'        SET MESSAGE_TEXT = 'Saldo insuficiente';    END IF;    -- Atualizar saldo  
                         UPDATE contas    SET saldo = saldo - p_valor    WHERE id_conta = p_conta;    -- Registrar movimentação  
                           INSERT INTO movimentacoes    (id_conta, tipo, valor, descricao)    VALUES    (p_conta, 'debito', p_valor, 'Saque');END $$DELIMITER ;
Database changed