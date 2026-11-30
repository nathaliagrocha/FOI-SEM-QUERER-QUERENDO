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

// Busca os dados básicos de um quiz específico pela view vw_quiz
function buscarPorId(id_quiz) {
    var instrucaoSql = `
        SELECT id_quiz, nome, total_questoes, pontuacao_maxima
        FROM vw_quiz
        WHERE id_quiz = ${id_quiz};
    `;
    return database.executar(instrucaoSql);
}

// Busca os indicadores (KPIs) gerais do usuário na view vw_desempenho_usuario
function buscarDesempenho(id_usuario) {
    var instrucaoSql = `
        SELECT pontuacao_total, total_de_acertos, percentual_geral, quizzes_concluidos
        FROM vw_desempenho_usuario
        WHERE id_usuario = ${id_usuario};
    `;
    return database.executar(instrucaoSql);
}

// Busca os 3 usuários com maior pontuação acumulada na view vw_ranking
function buscarRanking() {
    var instrucaoSql = `
        SELECT idUsuario, nomeUsuario, pontuacao_total
        FROM vw_ranking
        ORDER BY pontuacao_total DESC
        LIMIT 3;
    `;
    return database.executar(instrucaoSql);
}

// Busca a pontuação acumulada do usuário em cada quiz pela view vw_pontuacao_por_quiz
function buscarMaiorPontuacaoPorQuiz(id_usuario) {
    var instrucaoSql = `
        SELECT quiz_id, titulo, pontuacao_total
        FROM vw_pontuacao_por_quiz
        WHERE id_usuario = ${id_usuario}
        ORDER BY quiz_id;
    `;
    return database.executar(instrucaoSql);
}

// Busca a posição exata e a pontuação total do usuário na view vw_posicao_usuario
function buscarPosicaoUsuario(id_usuario) {
    var instrucaoSql = `
        SELECT pontuacao_total, posicao
        FROM vw_posicao_usuario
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