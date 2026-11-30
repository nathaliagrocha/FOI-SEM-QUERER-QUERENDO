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

INSERT INTO quiz (nome, total_questoes, pontuacao_maxima) VALUES
('Quiz Episodios', 20, 100.00),
('Quiz Acontecimentos', 20, 100.00),
('Quiz Personagens', 13, 100.00);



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




-- 1. Cards de KPIs no topo: soma os pontos, soma os acertos, calcula a porcentagem de acerto e conta quantos quizzes o usuário concluiu
SELECT 
    SUM(t.pontuacao) AS pontuacao_total,
    SUM(t.acertos) AS total_de_acertos,
    ROUND(SUM(t.acertos) / SUM(t.total_questoes) * 100, 2) AS percentual_geral,
    COUNT(t.id_tentativa) AS quizzes_concluidos
FROM usuario AS u
LEFT JOIN tentativa_quiz AS t ON u.id = t.id_usuario
WHERE u.id = 1
GROUP BY u.id;

-- 2. Pódio da Vila (Top 3): soma os pontos de cada usuário, ordena do maior para o menor e limita aos 3 primeiros
SELECT 
    u.id AS idUsuario,
    u.nome AS nomeUsuario,
    SUM(t.pontuacao) AS pontuacao_total
FROM usuario AS u
INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
GROUP BY u.id, u.nome
ORDER BY pontuacao_total DESC
LIMIT 3;

-- 3. Posição abaixo do pódio: monta o ranking geral de todos os usuários na subquery usando RANK() e depois filtra só o usuário desejado
SELECT pontuacao_total, posicao
FROM (
    SELECT 
        u.id AS id_usuario,
        SUM(t.pontuacao) AS pontuacao_total,
        RANK() OVER (ORDER BY SUM(t.pontuacao) DESC) AS posicao
    FROM usuario AS u
    INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
    GROUP BY u.id
) AS ranking
WHERE id_usuario = 1;

-- 4. Gráfico de Barras: soma a pontuação obtida pelo usuário em cada quiz separadamente e ordena pelo ID do quiz
SELECT 
    q.id_quiz AS quiz_id,
    q.nome AS titulo,
    SUM(t.pontuacao) AS pontuacao_total
FROM tentativa_quiz AS t
INNER JOIN quiz AS q ON t.id_quiz = q.id_quiz
WHERE t.id_usuario = 1
GROUP BY q.id_quiz, q.nome
ORDER BY q.id_quiz;