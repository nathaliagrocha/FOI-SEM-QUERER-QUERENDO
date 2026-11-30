var database = require("../database/config")

// Model: salvar_resultado
// Insere uma tentativa do quiz usando parâmetros (?) para evitar SQL Injection.
// O total de questões e a pontuação são definidos no servidor, e não pelo navegador.
function salvar_resultado(id_usuario, id_quiz, acertos, total_questoes, pontuacao) {
    var instrucaoSql = `
        INSERT INTO tentativa_quiz (id_usuario, id_quiz, acertos, total_questoes, pontuacao)
        VALUES (?, ?, ?, ?, ?);
    `;
    return database.executar(instrucaoSql, [
        id_usuario,
        id_quiz,
        acertos,
        total_questoes,
        pontuacao
    ]);
}

// Busca os dados básicos de um quiz específico diretamente na tabela quiz
function buscarPorId(id_quiz) {
    var instrucaoSql = `
        SELECT id_quiz, nome, total_questoes, pontuacao_maxima
        FROM quiz
        WHERE id_quiz = ${id_quiz};
    `;
    return database.executar(instrucaoSql);
}

// Busca os indicadores (KPIs) gerais do usuário diretamente nas tabelas usuario e tentativa_quiz
function buscarDesempenho(id_usuario) {
    var instrucaoSql = `
        SELECT 
            COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total,
            COALESCE(SUM(t.acertos), 0) AS total_de_acertos,
            COALESCE(ROUND(SUM(t.acertos) / NULLIF(SUM(t.total_questoes), 0) * 100, 2), 0) AS percentual_geral,
            COUNT(t.id_tentativa) AS quizzes_concluidos
        FROM usuario AS u
        LEFT JOIN tentativa_quiz AS t ON u.id = t.id_usuario
        WHERE u.id = ${id_usuario}
        GROUP BY u.id;
    `;
    return database.executar(instrucaoSql);
}

// Busca os 3 usuários com maior pontuação acumulada diretamente nas tabelas usuario e tentativa_quiz
function buscarRanking() {
    var instrucaoSql = `
        SELECT 
            u.id AS idUsuario,
            u.nome AS nomeUsuario,
            COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total
        FROM usuario AS u
        INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
        GROUP BY u.id, u.nome
        ORDER BY pontuacao_total DESC
        LIMIT 3;
    `;
    return database.executar(instrucaoSql);
}

// Busca a pontuação acumulada do usuário em cada quiz diretamente nas tabelas tentativa_quiz e quiz
function buscarMaiorPontuacaoPorQuiz(id_usuario) {
    var instrucaoSql = `
        SELECT 
            q.id_quiz AS quiz_id,
            q.nome AS titulo,
            COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total
        FROM tentativa_quiz AS t
        INNER JOIN quiz AS q ON t.id_quiz = q.id_quiz
        WHERE t.id_usuario = ${id_usuario}
        GROUP BY q.id_quiz, q.nome
        ORDER BY q.id_quiz;
    `;
    return database.executar(instrucaoSql);
}

// Busca a posição exata e a pontuação total do usuário usando subquery e RANK()
function buscarPosicaoUsuario(id_usuario) {
    var instrucaoSql = `
        SELECT pontuacao_total, posicao
        FROM (
            SELECT 
                u.id AS id_usuario,
                COALESCE(SUM(t.pontuacao), 0) AS pontuacao_total,
                CASE 
                    WHEN SUM(t.pontuacao) IS NULL OR SUM(t.pontuacao) = 0 THEN NULL
                    ELSE RANK() OVER (ORDER BY SUM(t.pontuacao) DESC)
                END AS posicao
            FROM usuario AS u
            LEFT JOIN tentativa_quiz AS t ON u.id = t.id_usuario
            GROUP BY u.id
        ) AS ranking
        WHERE id_usuario = ${id_usuario};
    `;
    return database.executar(instrucaoSql);
}

module.exports = {
    salvar_resultado,
    buscarPorId,
    buscarDesempenho,
    buscarRanking,
    buscarMaiorPontuacaoPorQuiz,
    buscarPosicaoUsuario
};