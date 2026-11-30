CREATE DATABASE chaves;

USE chaves;

-- TABELA PARA INSERÇÃO DE CADASTRO E CONSULTA PARA LOGIN
CREATE TABLE usuario(
id INT PRIMARY KEY AUTO_INCREMENT,
nome VARCHAR(45),
email VARCHAR (100) unique,
senha VARCHAR(255)
);

CREATE TABLE quiz (
    id_quiz INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    total_questoes INT NOT NULL,
    pontuacao_maxima DECIMAL(8,2) NOT NULL
);

CREATE TABLE tentativa_quiz (
    id_tentativa INT PRIMARY KEY AUTO_INCREMENT,
    id_usuario INT NOT NULL,
    id_quiz INT NOT NULL,
    acertos INT NOT NULL,
    total_questoes INT NOT NULL,
    pontuacao DECIMAL(8,2) NOT NULL,

    data_realizacao DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_usuario) REFERENCES usuario(id),
    FOREIGN KEY (id_quiz) REFERENCES quiz(id_quiz)
);

-- Retorna os dados básicos dos quizzes (usada para consultar regras antes de salvar resultados)
CREATE VIEW vw_quiz AS
SELECT id_quiz, nome, total_questoes, pontuacao_maxima
FROM quiz;

-- Calcula as KPIs gerais de cada usuário (pontos totais, acertos, percentual de acerto e total de tentativas)
CREATE VIEW vw_desempenho_usuario AS
SELECT 
    u.id AS id_usuario,
    COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total,
    COALESCE(SUM(t.acertos), 0) AS total_de_acertos,
    COALESCE(ROUND(SUM(t.acertos) / NULLIF(SUM(t.total_questoes), 0) * 100, 2), 0) AS percentual_geral,
    COUNT(t.id_tentativa) AS quizzes_concluidos
FROM usuario AS u
LEFT JOIN tentativa_quiz AS t ON u.id = t.id_usuario
GROUP BY u.id;

-- Soma a pontuação total acumulada de cada usuário para montar o pódio/ranking
CREATE VIEW vw_ranking AS
SELECT 
    u.id AS idUsuario,
    u.nome AS nomeUsuario,
    COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total
FROM usuario AS u
INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
GROUP BY u.id, u.nome;

-- Soma a pontuação acumulada do usuário em cada quiz separadamente (usada para montar o gráfico de barras)
CREATE VIEW vw_pontuacao_por_quiz AS
SELECT 
    t.id_usuario,
    q.id_quiz AS quiz_id,
    q.nome AS titulo,
    COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total
FROM tentativa_quiz AS t
INNER JOIN quiz AS q ON t.id_quiz = q.id_quiz
GROUP BY t.id_usuario, q.id_quiz, q.nome;

-- Calcula a posição exata de cada usuário no ranking geral com base na vw_ranking
CREATE VIEW vw_posicao_usuario AS
SELECT 
    u.id AS id_usuario,
    COALESCE(r.pontuacao_total, 0) AS pontuacao_total,
    CASE 
        WHEN r.pontuacao_total IS NULL OR r.pontuacao_total = 0 THEN NULL
        ELSE RANK() OVER (ORDER BY r.pontuacao_total DESC)
    END AS posicao
FROM usuario AS u
LEFT JOIN vw_ranking AS r ON u.id = r.idUsuario;

INSERT INTO quiz (nome, total_questoes, pontuacao_maxima) VALUES
('Quiz Episodios', 20, 100.00),
('Quiz Acontecimentos', 20, 100.00),
('Quiz Personagens', 13, 100.00);


-- Ver views existentes:
SHOW FULL TABLES WHERE TABLE_TYPE = 'VIEW';


select * from usuario;
select * from tentativa_quiz;
select * from quiz;

-- drop table usuario;
-- drop table quiz;
-- drop table tentativa_quiz;
-- SET FOREIGN_KEY_CHECKS = 0;
-- TRUNCATE TABLE tentativa_quiz;
-- TRUNCATE TABLE quiz;
-- TRUNCATE TABLE usuario;
-- SET FOREIGN_KEY_CHECKS = 1;




-- Soma todos os acertos do usuário 1 (Card: Total de acertos)
SELECT SUM(acertos) AS total_de_acertos
FROM tentativa_quiz
WHERE id_usuario = 1;

-- Calcula a porcentagem geral de acertos do usuário 1 (Card: Porcentagem geral de acertos)
SELECT ROUND(SUM(acertos) / NULLIF(SUM(total_questoes), 0) * 100, 2) AS percentual_geral
FROM tentativa_quiz
WHERE id_usuario = 1;

-- Conta quantos quizzes o usuário 1 já concluiu (Card: Quizzes concluídos)
SELECT COUNT(*) AS quizzes_concluidos
FROM tentativa_quiz
WHERE id_usuario = 1;

-- Busca os 3 usuários com maior pontuação somada para montar o pódio (Pódio da Vila)
SELECT 
    u.nome AS nomeUsuario,
    SUM(t.pontuacao) AS pontuacao_total
FROM usuario AS u
INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
GROUP BY u.id, u.nome
ORDER BY pontuacao_total DESC
LIMIT 3;

-- Soma a pontuação total do usuário 1 e exibe sua posição no ranking (Texto abaixo do pódio)
SELECT * FROM (
    SELECT 
        u.id AS id_usuario,
        u.nome,
        SUM(t.pontuacao) AS pontuacao_total,
        RANK() OVER (ORDER BY SUM(t.pontuacao) DESC) AS posicao
    FROM usuario AS u
    INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
    GROUP BY u.id, u.nome
) AS ranking
WHERE id_usuario = 1;
-- Soma a pontuação total do usuário 1 separada por cada quiz (Gráfico: Pontuação por quiz)
SELECT 
    q.nome AS titulo,
    SUM(t.pontuacao) AS pontuacao_total
FROM tentativa_quiz AS t
INNER JOIN quiz AS q ON t.id_quiz = q.id_quiz
WHERE t.id_usuario = 1
GROUP BY q.id_quiz, q.nome
ORDER BY q.id_quiz;