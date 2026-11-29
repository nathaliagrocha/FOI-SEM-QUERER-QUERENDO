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

// Model: buscarPorId
function buscarPorId(id_quiz) {
    var instrucaoSql = `
        SELECT id_quiz, nome, total_questoes, pontuacao_maxima
        FROM quiz
        WHERE id_quiz = ${id_quiz};
    `;
    return database.executar(instrucaoSql);
}

// Model: buscarDesempenho
function buscarDesempenho(id_usuario) {
    var instrucaoSql = `
        SELECT 
            COALESCE(SUM(pontuacao), 0) AS pontuacao_total,
            COALESCE(SUM(acertos), 0) AS total_de_acertos,
            COALESCE(ROUND(SUM(acertos) / SUM(total_questoes) * 100, 2), 0) AS percentual_geral,
            COUNT(*) AS quizzes_concluidos
        FROM tentativa_quiz
        WHERE id_usuario = ${id_usuario};
    `;
    return database.executar(instrucaoSql);
}

// Model: buscarRanking
// Soma todas as pontuações de cada usuário e pega os 3 maiores
function buscarRanking() {
    var instrucaoSql = `
        SELECT 
            u.id AS idUsuario,
            u.nome AS nomeUsuario,
            SUM(t.pontuacao) AS pontuacao_total
        FROM usuario AS u
        INNER JOIN tentativa_quiz AS t ON u.id = t.id_usuario
        GROUP BY u.id, u.nome
        ORDER BY pontuacao_total DESC
        LIMIT 3;
    `;
    return database.executar(instrucaoSql);
}

// Model: buscarMaiorPontuacaoPorQuiz
function buscarMaiorPontuacaoPorQuiz(id_usuario) {
    var instrucaoSql = `
        SELECT 
            q.id_quiz AS quiz_id,
            q.nome AS titulo,
            MAX(t.pontuacao) AS maior_pontuacao
        FROM tentativa_quiz AS t
        INNER JOIN quiz AS q ON t.id_quiz = q.id_quiz
        WHERE t.id_usuario = ${id_usuario}
        GROUP BY q.id_quiz, q.nome
        ORDER BY q.id_quiz;
    `;
    return database.executar(instrucaoSql);
}

// Model: buscarPosicaoUsuario
// Soma a pontuação do usuário logado; se não jogou, retorna 0
function buscarPosicaoUsuario(id_usuario) {
    var instrucaoSql = `
        SELECT 
            COALESCE(SUM(pontuacao), 0) AS pontuacao_total
        FROM tentativa_quiz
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