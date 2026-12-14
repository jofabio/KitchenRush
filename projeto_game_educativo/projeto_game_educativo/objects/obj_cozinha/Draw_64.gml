/// KITCHENRUSH | DRAW GUI | INTERFACE V3 (1280 x 720)
/// Este evento substitui TODO o Draw GUI antigo do obj_cozinha.
/// Todas as coordenadas da logica de jogo continuam iguais.
// -------------------------------------------------------------
// 1. PALETA E PREPARACAO
// -------------------------------------------------------------
var W = 1280;
var H = 720;
// Cores da cozinha variam conforme o nivel (cargo) com transicao suave.
var tema_alvo = temas_cozinha[min(mentor_nivel, array_length(temas_cozinha) - 1)];
tema_cor_fundo   = merge_color(tema_cor_fundo,   tema_alvo.fundo,   tema_velocidade);
tema_cor_piso    = merge_color(tema_cor_piso,    tema_alvo.piso,    tema_velocidade);
tema_cor_junta   = merge_color(tema_cor_junta,   tema_alvo.junta,   tema_velocidade);
tema_cor_madeira = merge_color(tema_cor_madeira, tema_alvo.madeira, tema_velocidade);
var cor_fundo = tema_cor_fundo;
var cor_piso = tema_cor_piso;
var cor_junta = tema_cor_junta;
var cor_madeira = tema_cor_madeira;
var cor_painel = make_color_rgb(30, 52, 49);
var cor_escuro = make_color_rgb(22, 38, 36);
var cor_claro = make_color_rgb(255, 248, 229);
var cor_ouro = make_color_rgb(243, 190, 95);
var cor_verde = make_color_rgb(75, 160, 103);

// Evita herdar alinhamento/alpha de telas ou eventos anteriores.
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);

// -------------------------------------------------------------
// 2. FUNDO, COZINHA EXPANDIDA E PISO
// -------------------------------------------------------------
draw_set_color(cor_fundo);
draw_rectangle(0, 0, W, H, false);

// Area jogavel: agora ocupa praticamente toda a largura do jogo.
draw_set_color(cor_piso);
draw_rectangle(24, 165, 1256, 626, false);

draw_set_color(cor_junta);
for (var gx = 20; gx <= 940; gx += 40) {
    var linha_x = ui_map_x(gx);
    draw_line(linha_x, 165, linha_x, 626);
}
for (var gy = 110; gy <= 615; gy += 40) {
    var linha_y = ui_map_y(gy);
    draw_line(24, linha_y, 1256, linha_y);
}

// Paredes com a mesma geometria da cozinha original.
draw_set_color(cor_madeira);
draw_rectangle(18, 157, 1262, 172, false);
draw_rectangle(18, 157, 31, 632, false);
draw_rectangle(1249, 157, 1262, 632, false);
draw_rectangle(18, 625, 1262, 632, false);

// -------------------------------------------------------------
// 3. ESTACOES PIXEL ART
// -------------------------------------------------------------
// Decoracao pela personalidade do mentor (fade ao trocar de nivel).
var decor_alvo = min(mentor_nivel, array_length(temas_cozinha) - 1);
if (decor_nivel != decor_alvo) {
    decor_alpha -= 0.06;
    if (decor_alpha <= 0) { decor_alpha = 0; decor_nivel = decor_alvo; }
} else decor_alpha = min(1, decor_alpha + 0.06);
desenhar_decoracao(decor_nivel, decor_alpha);
draw_set_alpha(1);

var est_sprites = [
    spr_est_frutas,
    spr_est_verduras,
    spr_est_graos,
    spr_est_proteinas,
    spr_est_laticinios,
    spr_est_bebidas
];
for (var i = 0; i < array_length(est_x); i++) {
    var ex = ui_map_x(est_x[i]);
    var ey = ui_map_y(est_y[i]);
    draw_set_color(c_white);
    draw_sprite_ext(est_sprites[i], 0, ex, ey, 1.18, 1.18, 0, c_white, 1);

    // Pequeno selo de estacao concluida, sem cobrir os alimentos.
    if (concluidos[i]) {
        draw_set_color(cor_verde);
        draw_circle(ex + 50, ey - 41, 16, false);
        draw_set_halign(fa_center);
        draw_set_color(c_white);
        draw_text(ex + 50, ey - 49, "OK");
        draw_set_halign(fa_left);
    }
}

// -------------------------------------------------------------
// 4. EQUIPAMENTOS DA COZINHA
// -------------------------------------------------------------
// Geladeira
var g1 = ui_map_x(65), g2 = ui_map_x(165);
var gt = ui_map_y(460), gb = ui_map_y(580);
draw_set_color(make_color_rgb(143, 176, 187));
draw_rectangle(g1, gt, g2, gb, false);
draw_set_color(make_color_rgb(84, 117, 128));
draw_rectangle(g1, ui_map_y(505), g2, ui_map_y(511), false);
draw_rectangle(g2 - 17, gt + 12, g2 - 12, gt + 38, false);
draw_rectangle(g2 - 17, gt + 59, g2 - 12, gb - 20, false);
draw_set_color(cor_escuro);
draw_text(g1 + 12, gb + 6, "GELADEIRA");

// Bancada de preparo
var bx1 = ui_map_x(350), bx2 = ui_map_x(610);
var by1 = ui_map_y(515), by2 = ui_map_y(585);
draw_set_color(make_color_rgb(113, 72, 43));
draw_rectangle(bx1, by1, bx2, by2, false);
draw_set_color(make_color_rgb(222, 177, 117));
draw_rectangle(bx1 + 10, by1 + 7, bx2 - 10, by2 - 9, false);
draw_set_color(cor_escuro);
draw_set_halign(fa_center);
draw_text((bx1 + bx2)/2, by1 + 22, "BANCADA DE PREPARO");
draw_set_halign(fa_left);


// -------------------------------------------------------------
// PIA - coordenadas da estacao
// -------------------------------------------------------------

var px1 = ui_map_x(625);
var px2 = ui_map_x(755);
var py1 = ui_map_y(515);
var py2 = ui_map_y(585);

// Nome da estacao
draw_set_color(cor_escuro);
draw_set_halign(fa_center);
draw_text((px1 + px2) / 2, py2 + 6, "PIA");
draw_set_halign(fa_left);


// FOGAO - coordenadas da estacao
var fx1 = ui_map_x(785);
var fx2 = ui_map_x(890);
var fy1 = ui_map_y(460);
var fy2 = ui_map_y(570);

// Nome da estacao
draw_set_color(cor_escuro);
draw_set_halign(fa_center);
draw_text((fx1 + fx2) / 2, fy2 + 6, "FOGAO");
draw_set_halign(fa_left);


// -------------------------------------------------------------
// 5. CHEF E PERSONAGEM (POSICOES LOGICAS PRESERVADAS)
// -------------------------------------------------------------
var chef_gui_x = ui_map_x(480);
var chef_gui_y = ui_map_y(400);
draw_set_color(c_white);
draw_sprite_ext(chef_sprite, floor(chef_frame), chef_gui_x, chef_gui_y,
                1.23, 1.23, 0, c_white, 1);
draw_set_color(cor_escuro);
draw_set_halign(fa_center);
draw_set_valign(fa_bottom);
draw_text(chef_gui_x, chef_gui_y - sprite_get_yoffset(chef_sprite) * 1.23 - 4, chef_atual().nome);
draw_set_halign(fa_left);
draw_set_valign(fa_top);

draw_set_color(c_white);
desenhar_personagem(ui_map_x(player_x), ui_map_y(player_y), 1.23,
                    dir_do_sprite(sprite_player), floor(frame_player),
                    global.save.equipado);

// -------------------------------------------------------------
// 6. BARRA SUPERIOR: IDENTIDADE, MISSAO E TEMPO
// -------------------------------------------------------------
draw_set_color(cor_painel);
draw_rectangle(0, 0, W, 157, false);

draw_set_color(cor_ouro);
draw_text_transformed(24, 15, "MESTRES DO SABOR", 1.65, 1.65, 0);
draw_set_color(c_white);
draw_text(26, 49, "Cargo: " + cargo + "   |   Jogador: " + nome_jogador);

// ========================================
// BARRA DE XP - PROGRESSAO REAL
// ========================================

// Faixa de XP do cargo atual (limites em cargos_xp, no Create)
var faixa_xp = xp_faixa();
var xp_inicio = faixa_xp.inicio;
var xp_meta = faixa_xp.meta;
var progresso_xp = faixa_xp.maximo ? 1 : clamp((xp - xp_inicio) / (xp_meta - xp_inicio), 0, 1);

// Icone de experiencia
draw_set_color(c_white);
draw_sprite(spr_xp, 0, 40, 83);

// Posicao e tamanho da barra
var barra_x = 65;
var barra_y = 77;
var barra_largura = 260;
var barra_altura = 12;

// Fundo da barra
draw_set_color(make_color_rgb(65, 76, 70));

draw_rectangle(
    barra_x,
    barra_y,
    barra_x + barra_largura,
    barra_y + barra_altura,
    false
);

// Preenchimento dourado
draw_set_color(cor_ouro);

draw_rectangle(
    barra_x,
    barra_y,
    barra_x + barra_largura * progresso_xp,
    barra_y + barra_altura,
    false
);

// Borda dourada da barra
draw_set_color(cor_ouro);

draw_rectangle(
    barra_x - 1,
    barra_y - 1,
    barra_x + barra_largura + 1,
    barra_y + barra_altura + 1,
    true
);

// Indicador de progresso de XP
draw_set_color(c_white);

var texto_xp;

if (faixa_xp.maximo) {
    texto_xp = "NIVEL MAXIMO";
} else {
    texto_xp = string(xp) + " / " + string(xp_meta) + " XP";
}

draw_text(
    barra_x + barra_largura + 15,
    barra_y - 2,
    texto_xp
);

// Restaura a cor
draw_set_color(c_white);

// ========================================
// CONTADOR VISUAL DE MOEDAS
// ========================================

// Posicao do contador na interface
var moeda_x = 570;
var moeda_y = 52;

// Desenha a moeda animada
draw_set_color(c_white);

draw_sprite_ext(
    spr_moeda,
    floor(current_time / 125) mod 8,
    moeda_x,
    moeda_y,
    0.5,
    0.5,
    0,
    c_white,
    1
);

// Saldo de moedas (global.save.moedas)
draw_set_color(cor_ouro);
draw_text(
    moeda_x + 25,
    moeda_y - 8,
    string(global.save.moedas)
);

// Restaura a cor
draw_set_color(c_white);

if (missao_ativa && !jogo_concluido) {
    var missao_topo = missoes[indice_missao];
    draw_set_color(cor_ouro);
    draw_text(26, 108, "MISSAO " + string(indice_missao + 1) + "/" + string(array_length(missoes))
                         + "  -  " + missao_topo.nome);
    draw_set_color(c_white);
    if (missao_topo.nivel != "final") {
        if (missao_topo.livre) draw_text(26, 132, "Meta: " + string(missao_topo.kcal_min) + "-" + string(missao_topo.kcal_max) + " kcal | " + missao_topo.dica);
        else draw_text(26, 132, "Dica: " + missao_topo.dica);
    }
    else draw_text(26, 132, "Final: 6 estacoes, 7-8 itens, 2 vegetais, 450-650 kcal | so perguntas dificeis | 1 erro reprova");
} else {
    draw_set_color(cor_claro);
    if (jogo_concluido) {
        draw_text(26, 108, "Todas as receitas concluidas. Parabens!");
    } else {
        draw_text(26, 108, "Encontre o Chef para iniciar sua proxima receita.");
    }
}

// Cronometro compacto, em destaque e sem invadir a sacola.
if (missao_ativa && tempo_missao_rodando) {
    var restante = ceil(max(0, tempo_restante_missao));
    var minutos = floor(restante / 60);
    var segundos = restante mod 60;
    var txt_segundos = string(segundos);
    if (segundos < 10) txt_segundos = "0" + txt_segundos;
    var total_barra = clamp(tempo_restante_missao / max(1, tempo_total_missao), 0, 1);
    var t_cor = cor_verde;
    if (restante <= 30) t_cor = make_color_rgb(214, 87, 74);

    draw_set_color(cor_escuro);
    draw_roundrect(728, 16, 916, 136, false);
    draw_set_color(cor_ouro);
    draw_set_halign(fa_center);
    draw_text(822, 25, "TEMPO RESTANTE");
    draw_set_color(t_cor);
    draw_text_transformed(822, 52, string(minutos) + ":" + txt_segundos, 2, 2, 0);
    draw_set_color(make_color_rgb(81, 102, 94));
    draw_rectangle(752, 108, 892, 119, false);
    draw_set_color(t_cor);
    draw_rectangle(752, 108, 752 + 140 * total_barra, 119, false);
    // Bonus de rapidez ao vivo: cai conforme o tempo passa.
    draw_set_color(cor_ouro);
    draw_text(822, 120, "Bonus: +" + string(bonus_rapidez_atual(missoes[indice_missao])) + " moedas");
    draw_set_halign(fa_left);
}

if (mostrar_botao_menu()) {
    var sobre_menu = cursor_sobre_botao_menu();
    draw_set_color(sobre_menu ? cor_ouro : cor_escuro);
    draw_roundrect(botao_menu.x1, botao_menu.y1, botao_menu.x2, botao_menu.y2, false);
    draw_set_color(cor_ouro);
    draw_roundrect(botao_menu.x1, botao_menu.y1, botao_menu.x2, botao_menu.y2, true);
    draw_set_color(sobre_menu ? cor_escuro : cor_ouro);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text((botao_menu.x1 + botao_menu.x2) / 2, (botao_menu.y1 + botao_menu.y2) / 2, "Voltar ao menu");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// -------------------------------------------------------------
// 7. SACOLA NO CANTO SUPERIOR DIREITO + LISTA DINAMICA
// -------------------------------------------------------------
// Painel dentro da GUI de 1280 pixels: X = 928 ate 1269.
draw_set_color(make_color_rgb(125, 92, 65));
draw_roundrect(928, 10, 1269, 151, false);
draw_set_color(cor_claro);
draw_roundrect(933, 15, 1264, 146, false);

// Icone em coluna exclusiva a esquerda, sem cruzar a lista ou o titulo.
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
var bag_icon_scale = 0.72;
var bag_icon_left = 944;
var bag_icon_top = 55;
var bag_icon_x = bag_icon_left + (sprite_get_xoffset(spr_sacola) - sprite_get_bbox_left(spr_sacola)) * bag_icon_scale;
var bag_icon_y = bag_icon_top + (sprite_get_yoffset(spr_sacola) - sprite_get_bbox_top(spr_sacola)) * bag_icon_scale;
draw_sprite_ext(spr_sacola, 0, bag_icon_x, bag_icon_y, bag_icon_scale, bag_icon_scale, 0, c_white, 1);
draw_set_color(cor_escuro);
draw_text_transformed(1008, 24, "SACOLA", 1.26, 1.26, 0);
draw_set_color(make_color_rgb(111, 76, 44));
var sacola_qtd = array_length(sacola);
draw_set_halign(fa_right);
draw_text_transformed(1250, 22, string(sacola_qtd), 1.6, 1.6, 0);
draw_set_halign(fa_left);

// Usa a quantidade da receita, inclusive nas missoes livres.
// Mostra todos os ingredientes desde o primeiro, sem janela de apenas 3 itens.
var total_necessario = 3;
if (missao_ativa && !jogo_concluido) {
    total_necessario = missoes[indice_missao].quantidade;
}
var sacola_slots = max(total_necessario, sacola_qtd);
var sacola_cols = sacola_slots > 4 ? 2 : 1;
var sacola_rows = max(1, ceil(sacola_slots / sacola_cols));
var sacola_list_x = 1008;
var sacola_col_w = (1254 - sacola_list_x) / sacola_cols;
var sacola_row_h = min(20, 84 / sacola_rows);
for (var s = 0; s < sacola_slots; s++) {
    var bag_x = sacola_list_x + (s div sacola_rows) * sacola_col_w;
    var bag_y = 57 + (s mod sacola_rows) * sacola_row_h;
    var bag_text = "[ ] Aguardando...";
    if (s < sacola_qtd) {
        draw_set_color(make_color_rgb(38, 128, 73));
        bag_text = "[+] " + string(sacola[s]);
    } else {
        draw_set_color(make_color_rgb(139, 136, 127));
    }
    // Ajusta apenas quando necessario para manter nomes completos dentro da coluna.
    var bag_scale = min(1, (sacola_col_w - 10) / max(1, string_width(bag_text)),
                            (sacola_row_h - 2) / max(1, string_height(bag_text)));
    draw_text_transformed(bag_x, bag_y, bag_text, bag_scale, bag_scale, 0);
}

// -------------------------------------------------------------
// 8. FALA DO CHEF EM BALAO DE QUADRINHOS CENTRALIZADO
// -------------------------------------------------------------

var chef_falando = (string_pos("Chef:", mensagem) == 1);

if (chef_falando && !pergunta_ativa && !preparo_ativo
    && tempo_mensagem_conclusao <= 0 && falha_missao_visivel <= 0) {

    var fala_chef = string_trim(string_delete(mensagem, 1, 5));

    // Borda externa do balao
    draw_set_color(make_color_rgb(81, 63, 44));
    draw_roundrect(407, 275, 873, 390, false);

    // Cauda do balao
    draw_triangle(630, 386, 650, 386, 641, 410, false);

    // Fundo interno
    draw_set_color(cor_claro);
    draw_roundrect(412, 280, 868, 385, false);
    draw_triangle(634, 382, 646, 382, 641, 402, false);

    // Titulo centralizado
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);

    draw_set_color(make_color_rgb(145, 89, 48));
    draw_text(640, 292, "CHEF:");

    // Mensagem centralizada e com quebra de linha
    draw_set_color(cor_escuro);
    draw_text_ext(640, 323, fala_chef, 18, 390);

    // Restaurar alinhamento
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}


// -------------------------------------------------------------
// 9. RODAPE FIXO: MENSAGENS + CONTROLES NO CANTO INFERIOR DIREITO
// -------------------------------------------------------------
draw_set_color(make_color_rgb(40, 63, 57));
draw_rectangle(0, 637, W, 720, false);

// Mensagem / feedback com contraste alto, no rodape.
draw_set_color(make_color_rgb(125, 92, 65));
draw_roundrect(24, 646, 922, 710, false);
draw_set_color(cor_claro);
draw_roundrect(29, 651, 917, 705, false);
draw_set_color(make_color_rgb(129, 81, 43));
draw_text(41, 657, "MENSAGEM");
draw_set_color(cor_escuro);
var msg_rodape = mensagem;
if (chef_falando) msg_rodape = mensagem_missao;
draw_text_ext(41, 680, msg_rodape, 18, 855);

// Painel dos comandos ancorado ao lado DIREITO e INFERIOR.
draw_set_color(cor_escuro);
draw_roundrect(938, 646, 1265, 710, false);
draw_set_color(cor_ouro);
draw_text(955, 650, "CONTROLES");

var desenhar_tecla = function(_x, _y, _rotulo) {
    var largura = max(22, ceil(string_width(_rotulo) * 0.85) + 10);
    draw_set_color(make_color_rgb(100, 122, 110));
    draw_roundrect(_x, _y, _x + largura, _y + 17, false);
    draw_set_color(make_color_rgb(229, 237, 226));
    draw_roundrect(_x + 1, _y + 1, _x + largura - 1, _y + 14, false);
    draw_set_color(make_color_rgb(28, 42, 36));
    draw_text_transformed(_x + (largura - string_width(_rotulo) * 0.85) / 2, _y + 1, _rotulo, 0.85, 0.85, 0);
    return _x + largura + 5;
};

var x_mover = desenhar_tecla(950, 671, "WASD");
x_mover = desenhar_tecla(x_mover, 671, "SETAS");
var x_interagir = desenhar_tecla(950, 690, "E");
var x_loja = desenhar_tecla(1128, 671, "L");
var x_responder = desenhar_tecla(1128, 690, "1-4");
draw_set_color(c_white);
draw_text(x_mover, 672, "Mover");
draw_text(x_interagir, 691, "Interagir");
draw_text(x_loja, 672, "Loja");
draw_text(x_responder, 691, "Responder");

// -------------------------------------------------------------
// 10. PERGUNTA NUTRICIONAL E RESULTADO (MODAL CENTRAL)
// -------------------------------------------------------------
if (pergunta_ativa) {
    var fonte_anterior = draw_get_font();
    if (fonte_quiz != -1) draw_set_font(fonte_quiz);
    draw_set_alpha(0.64);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(88, 65, 44));
    draw_roundrect(240, 187, 1040, 621, false);
    draw_set_color(cor_claro);
    draw_roundrect(246, 193, 1034, 615, false);
    draw_set_color(cor_painel);
    draw_roundrect(262, 205, 1018, 252, false);
    var resposta_certa = resultado_pergunta == "acerto";
    var resposta_errada = resultado_pergunta == "erro";
    var pergunta_final = (missoes[indice_missao].nivel == "final");
    var titulo_pergunta = pergunta_final ? "DESAFIO FINAL - PERGUNTA DIFÍCIL" : "DESAFIO DE NUTRIÇÃO";
    if (resposta_certa) titulo_pergunta = "RESPOSTA CORRETA!";
    if (resposta_errada) titulo_pergunta = "RESPOSTA INCORRETA!";
    draw_set_color(resposta_errada ? make_color_rgb(255, 180, 162) : cor_ouro);
    draw_text_transformed(288, 214, titulo_pergunta, 1.38, 1.38, 0);

    if (resultado_pergunta != "") {
        if (resposta_certa) {
            draw_set_color(make_color_rgb(38, 110, 65));
            draw_text_ext(288, 275, opcoes[correta], 22, 555);
            draw_set_color(cor_escuro);
            draw_text_ext(288, 337, explicacao_resposta, 22, 555);
        } else {
            draw_set_color(cor_escuro);
            draw_text_ext(288, 275, pergunta_final ? "No desafio final, um único erro encerra a prova. A Chefe Sofia vai avaliar o seu resultado." : "Para tentar novamente, pressione E na mesma estação depois de fechar este aviso.", 22, 555);
        }
        draw_set_color(cor_painel);
        var texto_continuar = resposta_certa ? "ENTER  Continuar para o minigame" : (pergunta_final ? "ENTER  Falar com a Chefe Sofia" : "ENTER  Voltar à cozinha");
        draw_roundrect(285, 536, max(606, 321 + ceil(string_width(texto_continuar))), 581, false);
        draw_set_color(cor_ouro);
        draw_text(303, 550, texto_continuar);
    } else {
        draw_set_color(cor_escuro);
        draw_text_ext(288, 273, pergunta, 21, 684);
        // A largura de quebra acompanha a largura interna real da caixa.
        // Preserva o espaco do personagem e as quatro alternativas no modal.
        var opt_x1 = 285, opt_x2 = 850;
        var opt_h = 52, opt_pad_x = 16, opt_pad_y = 5;
        var opt_w = opt_x2 - opt_x1 - 2 * opt_pad_x;
        var opt_inner_h = opt_h - 2 * opt_pad_y;
        for (var p = 0; p < array_length(opcoes); p++) {
            var opt_y = 366 + 57 * p;
            var opt_text = string(p + 1) + ")  " + opcoes[p];
            var opt_sep = max(19, string_height("Ag"));
            var opt_text_h = max(1, string_height_ext(opt_text, opt_sep, opt_w));
            var opt_text_w = max(1, string_width_ext(opt_text, opt_sep, opt_w));
            // Reduz somente se o texto quebrado ainda exceder a area interna.
            var opt_scale = min(1, opt_inner_h / opt_text_h, opt_w / opt_text_w);
            draw_set_color(make_color_rgb(220, 230, 215));
            draw_roundrect(opt_x1, opt_y, opt_x2, opt_y + opt_h, false);
            draw_set_color(cor_escuro);
            draw_text_ext_transformed(opt_x1 + opt_pad_x,
                opt_y + (opt_h - opt_text_h * opt_scale) / 2,
                opt_text, opt_sep, opt_w, opt_scale, opt_scale, 0);
        }
    }

	/// ESTAGIARIO PENSANDO - CAIXA DE PERGUNTAS
	draw_set_color(c_white);

	draw_sprite_ext(
	    spr_player_baixo,
	    0,
	    930,
	    420,
	    0.18,
	    0.18,
	    0,
	    c_white,
	    1
	);

    draw_set_font(fonte_anterior);
}

// -------------------------------------------------------------
// 11. MINIGAMES POR ESTACAO (REDESENHADOS E CENTRALIZADOS)
// -------------------------------------------------------------
if (corte_ativo || arroz_ativo || frango_ativo || fruta_ativo || leite_ativo || bebida_ativo) {
    var mx1 = 290, my1 = 220, mx2 = 990, my2 = 545;
    var bx = 390, by = 372, bw = 500;
    draw_set_alpha(0.64);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(94, 68, 47));
    draw_roundrect(mx1, my1, mx2, my2, false);
    draw_set_color(cor_painel);
    draw_roundrect(mx1 + 5, my1 + 5, mx2 - 5, my2 - 5, false);
    draw_set_color(cor_ouro);
    draw_set_halign(fa_center);

    var titulo_mini = "DESAFIO";
    var instrucao_mini = "";
    if (corte_ativo) {
        titulo_mini = "CORTE O INGREDIENTE!";
        instrucao_mini = "Aperte ESPACO quando o marcador estiver no verde.";
    } else if (arroz_ativo) {
        titulo_mini = "COZINHE O GRAO!";
        instrucao_mini = "Aperte ESPACO no ponto ideal do cozimento.";
    } else if (frango_ativo) {
        titulo_mini = "PREPARE A PROTEINA!";
        instrucao_mini = "Use SETA CIMA e SETA BAIXO para controlar a temperatura.";
    } else if (fruta_ativo) {
        titulo_mini = "FRUTAS - DESAFIO DE AGILIDADE";
        instrucao_mini = "Pressione o numero indicado (0 a 9).";
    } else if (leite_ativo) {
        titulo_mini = "LATICINIOS - MEDIDA CERTA";
        instrucao_mini = "Segure ESPACO; solte entre " + string(leite_zona_inicio) + "% e " + string(leite_zona_fim) + "%.";
    } else if (bebida_ativo) {
        titulo_mini = "BEBIDAS - MISTURA NO RITMO";
        instrucao_mini = "Pressione a tecla indicada na zona verde." ;
    }

    draw_text_transformed(640, 246, titulo_mini, 1.34, 1.34, 0);
    draw_set_color(c_white);
    draw_text(640, 300, instrucao_mini);
    draw_set_halign(fa_left);

    if (corte_ativo || arroz_ativo || frango_ativo || leite_ativo || bebida_ativo) {
        // Barra, com zona de acerto verde e marcador amarelo.
        draw_set_color(make_color_rgb(94, 101, 102));
        draw_rectangle(bx, by, bx + bw, by + 32, false);
        var zona_ini = 0, zona_fim = 100, valor = 0;
        if (corte_ativo) {
            zona_ini = corte_zona_inicio; zona_fim = corte_zona_fim;
            valor = corte_posicao;
        } else if (arroz_ativo) {
            zona_ini = arroz_zona_inicio; zona_fim = arroz_zona_fim;
            valor = arroz_progresso;
        } else if (frango_ativo) {
            zona_ini = frango_zona_inicio; zona_fim = frango_zona_fim;
            valor = frango_temperatura;
        } else if (leite_ativo) {
            zona_ini = leite_zona_inicio; zona_fim = leite_zona_fim; valor = leite_nivel;
        } else {
            zona_ini = bebida_zona_ini; zona_fim = bebida_zona_fim;
            valor = bebida_fase;
        }
        draw_set_color(cor_verde);
        draw_rectangle(bx + bw * zona_ini/100, by,
                       bx + bw * zona_fim/100, by + 32, false);
        draw_set_color(cor_ouro);
        var marca = bx + bw * clamp(valor, 0, 100)/100;
        draw_rectangle(marca - 4, by - 8, marca + 4, by + 40, false);
    }

    draw_set_halign(fa_center);
    draw_set_color(c_white);
    if (fruta_ativo) {
        draw_set_color(cor_ouro);
        draw_text_transformed(640, 342, string(fruta_alvo), 3, 3, 0);
        draw_set_color(c_white);
        draw_text(640, 422, "Acertos: " + string(fruta_acertos) + "/" + string(fruta_meta)
                       + "   |   Tempo: " + string(ceil(fruta_tempo/room_speed)) + " s");
        draw_text(640, 447, "Falhas: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
    } else if (corte_ativo) {
        draw_text(640, 423, "Cortes: " + string(corte_acertos) + "/3   |   Falhas: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
    } else if (arroz_ativo) {
        draw_text(640, 423, "Cozimento: " + string(floor(arroz_progresso))
                       + "%   |   Falhas: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
    } else if (frango_ativo) {
        draw_text(640, 423, "Temperatura: " + string(floor(frango_temperatura)) + "%");
        draw_text(640, 448, "Tempo ideal: " + string(floor(frango_tempo_ideal / room_speed))
                       + " / " + string(floor(frango_tempo_necessario / room_speed)) + " s | Falhas: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
    } else if (leite_ativo) {
        draw_text(640, 423, "Dosagem: " + string(floor(leite_nivel)) + "%  | Falhas: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
    } else if (bebida_ativo) {
        draw_set_color(cor_ouro);
        draw_text_transformed(640, 323, bebida_alvo == 1 ? "[ A ]" : "[ D ]", 1.6, 1.6, 0);
        draw_set_color(c_white);
        draw_text(640, 423, "Mistura: " + string(bebida_progresso) + "/" + string(bebida_meta) + " | Falhas: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
        draw_set_color(make_color_rgb(94, 101, 102));
        draw_roundrect(390, 456, 890, 468, false);
        draw_set_color(cor_verde);
        if (bebida_progresso > 0) draw_roundrect(390, 456, 390 + 500 * bebida_progresso / max(1, bebida_meta), 468, false);
    }
    draw_set_color(cor_ouro);
    draw_text_ext(640, 495, mensagem_preparo, 18, 610);
    draw_set_halign(fa_left);
}

// -------------------------------------------------------------
// 12. MINIGAME DE MONTAGEM (SEQUENCIA + CRONOMETRO)
// -------------------------------------------------------------
if (montagem_ativa) {
    draw_set_alpha(0.64);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);

    var cx = W / 2;
    var cy = H / 2;
    var x1 = cx - 330;
    var y1 = cy - 235;
    var x2 = cx + 330;
    var y2 = cy + 230;

    draw_set_color(make_color_rgb(111, 77, 51));
    draw_roundrect(x1, y1, x2, y2, false);
    draw_set_color(cor_painel);
    draw_roundrect(x1 + 6, y1 + 6, x2 - 6, y2 - 6, false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(cor_ouro);
    draw_text_transformed(cx, y1 + 42, "MONTAGEM DO PRATO", 1.45, 1.45, 0);

    var tempo_segundos = max(0, ceil(montagem_cronometro / room_speed));
    var tempo_total_montagem = montagem_tempo_jogo;
    if (montagem_fase == 0) tempo_total_montagem = montagem_tempo_memoria;
    var proporcao = clamp(montagem_cronometro / max(1, tempo_total_montagem), 0, 1);
    var cor_tempo = cor_verde;
    if (proporcao <= 0.5) cor_tempo = cor_ouro;
    if (montagem_fase == 1 && tempo_segundos <= 3) {
        cor_tempo = c_red;
        if (floor(current_time / 250) mod 2 == 0) cor_tempo = c_white;
    }
    draw_set_color(make_color_rgb(50, 76, 78));
    draw_roundrect(cx - 126, y1 + 82, cx + 126, y1 + 172, false);
    draw_set_color(cor_tempo);
    draw_text_transformed(cx, y1 + 126, string(tempo_segundos), 2.6, 2.6, 0);
    draw_set_color(make_color_rgb(75, 92, 95));
    draw_rectangle(cx - 225, y1 + 195, cx + 225, y1 + 209, false);
    draw_set_color(cor_tempo);
    draw_rectangle(cx - 225, y1 + 195, cx - 225 + 450 * proporcao, y1 + 209, false);
    draw_set_color(c_white);
    if (montagem_fase == 0) {
        draw_text(cx, y1 + 245, "MEMORIZE A SEQUENCIA!");
    } else {
        draw_text(cx, y1 + 245, "REPITA A SEQUENCIA!");
    }

    var setas = ["", "^", "v", "<", ">"]; // mesma codificacao do STEP
    for (var m = 0; m < montagem_tamanho; m++) {
        var sx = cx - (montagem_tamanho - 1) * 45 + m * 90;
        var montage_y = y1 + 315;
        var correto = (montagem_fase == 1 && m < montagem_posicao);
        draw_set_color(correto ? cor_verde : make_color_rgb(78, 104, 106));
        draw_roundrect(sx - 35, montage_y - 34, sx + 35, montage_y + 34, false);
        draw_set_color(cor_claro);
        var letra = "?";
        if (montagem_fase == 0) letra = setas[montagem_sequencia[m]];
        else if (correto) letra = "OK";
        draw_text_transformed(sx, montage_y, letra, 1.65, 1.65, 0);
    }
    draw_set_color(c_white);
    if (montagem_fase == 0) draw_text(cx, y1 + 382, "Prepare-se para repetir as setas!");
    else draw_text(cx, y1 + 382, "USE AS SETAS DO TECLADO!");
    draw_set_color(cor_ouro);
    draw_text(cx, y1 + 420, "FALHAS: " + string(mini_erros) + "/" + string(limite_erros_minigame()));
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// -------------------------------------------------------------
// 13. CONFIRMACAO / FALHA DE MISSAO
// -------------------------------------------------------------
if (tempo_mensagem_conclusao > 0) {
    var cx = W/2, cy = H/2;
    draw_set_alpha(0.65);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(27, 76, 57));
    draw_roundrect(cx-355, cy-165, cx+355, cy+165, false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(cor_ouro);
    draw_text_transformed(cx, cy-113, "RECEITA CONCLUIDA!", 1.8, 1.8, 0);
    draw_set_color(c_white);
    draw_text(cx, cy-50, receita_concluida_nome);
    draw_set_color(make_color_rgb(137, 230, 155));
    draw_text_transformed(cx, cy+2, "+"+string(xp_ganho_missao)+" XP", 1.7, 1.7, 0);
    draw_set_color(cor_ouro);
    draw_text_transformed(cx, cy+34, "+"+string(moedas_ganhas_missao)+" moedas", 1.2, 1.2, 0);
    draw_set_color(make_color_rgb(137, 230, 155));
    draw_text(cx, cy+84, "Base " + string(moedas_base_missao) + " + rapidez " + string(moedas_bonus_rapidez)
                       + "  (sobrou " + string(tempo_restante_pct) + "% do tempo)");
    draw_set_color(cor_ouro);
    draw_text(cx, cy+60, classificacao_missao);
    draw_set_color(c_white);
    draw_text(cx, cy+111, "Volte ao Chef para continuar!");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}
if (falha_missao_visivel > 0) {
    var cx = W/2, cy = H/2;
    draw_set_alpha(0.65);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(113, 38, 42));
    draw_roundrect(cx-355, cy-130, cx+355, cy+130, false);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(cor_ouro);
    draw_text_transformed(cx, cy-73, "MISSAO FALHOU!", 1.75, 1.75, 0);
    draw_set_color(c_white);
    draw_text(cx, cy, "TEMPO ESGOTADO!");
    draw_text(cx, cy+60, "Fale com o Chef para tentar novamente.");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}


// -------------------------------------------------------------
// SELECAO DE INGREDIENTE (FASES LIVRES)
// -------------------------------------------------------------
if (selecao_ativa) {
    draw_set_alpha(0.75); draw_set_color(c_black);
    draw_rectangle(0,157,W,637,false); draw_set_alpha(1);
    draw_set_color(cor_painel); draw_roundrect(300,175,980,625,false);
    draw_set_halign(fa_center); draw_set_color(cor_ouro);
    draw_text_transformed(640,194,"ESCOLHA UM INGREDIENTE",1.2,1.2,0);
    draw_set_color(c_white);
    var total_escolhas = min(9,array_length(selecao_opcoes));
    for(var item_escolha=0;item_escolha<total_escolhas;item_escolha++) {
        var alimento_escolha=banco_ingredientes[selecao_opcoes[item_escolha]];
        draw_text(640,237+item_escolha*35,string(item_escolha+1)+") "+alimento_escolha.nome+"  ("+string(alimento_escolha.kcal)+" kcal)");
    }
    draw_set_color(cor_ouro); draw_text(640,584,"1-9: escolher | 0 / ESC: cancelar");
    draw_set_halign(fa_left);
}

// Garante que o estado de desenho nao contamine outros objetos.
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);



// -------------------------------------------------------------
// 14. SPRITE DA PIA INDUSTRIAL
// -------------------------------------------------------------


if (!pergunta_ativa) {

    // Posicao da estacao PIA na interface
    var pia_centro_x = (px1 + px2) / 2;
    var pia_centro_y = (py1 + py2) / 2;

    // Dimensoes do sprite
    var pia_largura = 140;
    var pia_altura = 80;

    // Escalas proporcionais ao tamanho desejado
    var pia_escala_x = pia_largura / sprite_get_width(spr_pia);
    var pia_escala_y = pia_altura / sprite_get_height(spr_pia);

    // Desenha a pia na estacao correta
    draw_sprite_ext(
        spr_pia,
        0,
        pia_centro_x,
        pia_centro_y,
        pia_escala_x,
        pia_escala_y,
        0,
        c_white,
        1
    );
}

altura_pia = 80;



// -------------------------------------------------------------
// 15. SPRITE DO FOGAO INDUSTRIAL
// -------------------------------------------------------------

var fogao_centro_x = (fx1 + fx2) / 2;
var fogao_centro_y = (fy1 + fy2) / 2;

var fogao_largura = 125;
var fogao_altura = 120;

var fogao_escala_x = fogao_largura / sprite_get_width(spr_fogao);
var fogao_escala_y = fogao_altura / sprite_get_height(spr_fogao);

draw_sprite_ext(
    spr_fogao,
    0,
    fogao_centro_x,
    fogao_centro_y,
    fogao_escala_x,
    fogao_escala_y,
    0,
    c_white,
    1
);


// -------------------------------------------------------------
// 16. AVISO DE NOVO CARGO + LOJA DE SKINS (por cima de tudo)
// -------------------------------------------------------------
if (aviso_cargo_tempo > 0) {
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(cor_escuro);
    draw_roundrect(W/2 - 340, 166, W/2 + 340, 206, false);
    draw_set_color(cor_ouro);
    draw_roundrect(W/2 - 340, 166, W/2 + 340, 206, true);
    draw_text_transformed(W/2, 187, aviso_cargo, 1.2, 1.2, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

if (loja_aberta) {
    // fundo escurecido
    draw_set_alpha(0.78);
    draw_set_color(c_black);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);

    // painel principal
    draw_set_color(cor_painel);
    draw_roundrect(190, 168, 1090, 628, false);
    draw_set_color(cor_ouro);
    draw_roundrect(190, 168, 1090, 628, true);

    // titulo e saldo
    draw_set_color(cor_ouro);
    draw_text_transformed(215, 182, "LOJA DA COZINHA", 1.4, 1.4, 0);
    draw_set_color(c_white);
    draw_sprite_ext(spr_moeda, floor(current_time / 125) mod 8, 985, 197, 0.5, 0.5, 0, c_white, 1);
    draw_set_color(cor_ouro);
    draw_text(1008, 189, string(global.save.moedas));

    // abas de categoria
    for (var lj_c = 0; lj_c < array_length(categorias_loja); lj_c++) {
        var lj_tx = 215 + lj_c * 210;
        var lj_ativa = (lj_c == loja_cat);
        draw_set_color(lj_ativa ? cor_ouro : cor_escuro);
        draw_roundrect(lj_tx, 228, lj_tx + 196, 262, false);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(lj_ativa ? cor_escuro : c_white);
        draw_text(lj_tx + 98, 245, categorias_loja[lj_c].nome);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }

    // lista de itens da categoria
    var lj_lista = itens_da_categoria(categorias_loja[loja_cat].id);
    var lj_n = array_length(lj_lista);

    if (lj_n == 0) {
        draw_set_color(c_white);
        draw_text_ext(215, 295, "Nenhum item nesta categoria ainda.", 20, 380);
    }

    for (var lj_i = 0; lj_i < lj_n; lj_i++) {
        var lj_it = lj_lista[lj_i];
        var lj_y = 282 + lj_i * 46;
        var lj_sel = (lj_i == loja_sel);

        draw_set_color(lj_sel ? make_color_rgb(52, 84, 78) : cor_escuro);
        draw_roundrect(215, lj_y, 595, lj_y + 40, false);
        if (lj_sel) {
            draw_set_color(cor_ouro);
            draw_roundrect(215, lj_y, 595, lj_y + 40, true);
        }

        draw_set_color(c_white);
        draw_text(230, lj_y + 11, lj_it.nome);

        var lj_txt, lj_cor;
        if (item_equipado(lj_it.id)) {
            lj_txt = "EQUIPADO"; lj_cor = cor_verde;
        } else if (item_comprado(lj_it.id)) {
            lj_txt = "COMPRADO"; lj_cor = c_white;
        } else if (global.save.moedas >= lj_it.preco) {
            lj_txt = string(lj_it.preco) + " moedas"; lj_cor = cor_ouro;
        } else {
            lj_txt = string(lj_it.preco) + " moedas"; lj_cor = make_color_rgb(214, 96, 96);
        }
        draw_set_color(lj_cor);
        draw_set_halign(fa_right);
        draw_text(580, lj_y + 11, lj_txt);
        draw_set_halign(fa_left);
    }

    // previa do personagem com o item selecionado
    draw_set_color(cor_escuro);
    draw_roundrect(625, 282, 1065, 560, false);

    if (lj_n > 0) {
        var lj_ver = lj_lista[loja_sel];
        var lj_prev = {
            roupa: global.save.equipado.roupa,
            chapeu: global.save.equipado.chapeu,
            oculos: global.save.equipado.oculos,
            acessorio: global.save.equipado.acessorio
        };
        // previa mostra so o item selecionado: acessorio (sozinho) ou skin
        if (lj_ver.cat != "roupa") { lj_prev.chapeu = ""; lj_prev.oculos = ""; lj_prev.acessorio = ""; }
        variable_struct_set(lj_prev, lj_ver.cat, lj_ver.id);

        draw_set_halign(fa_center);
        draw_set_color(cor_ouro);
        draw_text(845, 292, lj_ver.nome);
        draw_set_color(c_white);
        desenhar_personagem(845, 540, 3.4, "baixo", floor(current_time / 160) mod 4, lj_prev);
        draw_set_halign(fa_left);
    }

    // mensagem de compra / erro
    draw_set_color(cor_claro);
    draw_text_transformed(215, 565, loja_msg, min(1, 840 / max(1, string_width(loja_msg))), min(1, 840 / max(1, string_width(loja_msg))), 0);

    // comandos
    draw_set_color(cor_ouro);
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    var _lj_help1 = "A/D ou setas: categoria     W/S ou setas: item";
    var _lj_help2 = "ENTER: comprar / equipar / tirar     L ou ESC: fechar";
    var _lj_scale = min(1, 840 / max(1, string_width(_lj_help1), string_width(_lj_help2)), 14 / max(1, string_height(_lj_help2)));
    draw_text_transformed(640, 586, _lj_help1, _lj_scale, _lj_scale, 0);
    draw_text_transformed(640, 602, _lj_help2, _lj_scale, _lj_scale, 0);
    draw_set_halign(fa_left);
}

if (estacao_preparo != "") {
    var usando_pia = estacao_preparo == "pia";
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_alpha(0.66);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);
    draw_set_color(cor_madeira);
    draw_roundrect(245, 183, 1035, 619, false);
    draw_set_color(cor_claro);
    draw_roundrect(251, 189, 1029, 613, false);
    draw_set_color(cor_painel);
    draw_roundrect(271, 207, 1009, 254, false);
    draw_set_color(cor_ouro);
    draw_text_transformed(292, 219, usando_pia ? "PIA" : "FOGAO", 1.4, 1.4, 0);

    if (usando_pia) {
        var limpas = 0;
        for (var zona = 0; zona < array_length(pia_limpeza); zona++) {
            if (pia_limpeza[zona] >= 1) limpas++;
        }
        draw_set_color(cor_escuro);
        draw_text(292, 271, "Lavando: " + preparo_ingredientes[preparo_item]);
        draw_text(682, 271, "Ingredientes: " + string(preparo_item + 1) + "/" + string(array_length(preparo_ingredientes)));
        draw_text(292, 297, "Areas limpas: " + string(limpas) + "/3");
        draw_text(682, 297, pia_virada ? "Verso" : "Frente");

        // Cuba, alimento genérico e pontos da face que está voltada para cima.
        draw_set_color(make_color_rgb(117, 145, 149));
        draw_roundrect(317, 333, 963, 527, false);
        draw_set_color(make_color_rgb(62, 95, 105));
        draw_roundrect(332, 348, 948, 512, false);
        draw_set_color(make_color_rgb(65, 118, 63));
        draw_ellipse(pia_x - 90, pia_y - 30, pia_x + 90, pia_y + 30, false);
        draw_set_color(make_color_rgb(153, 198, 98));
        draw_ellipse(pia_x - 83, pia_y - 25, pia_x + 83, pia_y + 25, false);
        for (var zona = 0; zona < array_length(pia_limpeza); zona++) {
            if (pia_virada != (zona == 1)) continue;
            var ponto_x = pia_x + (zona - 1) * 55;
            var avancou = pia_limpeza[zona];
            draw_set_color(avancou >= 1 ? cor_verde : cor_madeira);
            draw_circle(ponto_x, pia_y, avancou >= 1 ? 8 : 16 - 8 * avancou, false);
        }
        draw_set_color(make_color_rgb(190, 218, 219));
        draw_roundrect(572, 332, 628, 358, false);
        draw_set_color(make_color_rgb(164, 229, 255));
        draw_set_alpha(0.55);
        draw_rectangle(580, 358, 620, 450, false);
        draw_set_alpha(1);
        draw_set_color(cor_escuro);
        draw_text(292, 545, "WASD ou setas: mover   E: virar   ESC: sair");
        draw_text(292, 574, "Passe cada marca sob a agua ate ela mudar de cor.");
    } else {
        var tempo_x = 292;
        var tempo_largura = 344;
        var em_ponto = fogao_tempo >= 0.8 && fogao_tempo <= 1.65;
        var retirando = array_length(fogao_opcoes) == 0;
        draw_set_color(cor_escuro);
        draw_text(292, 275, "Panela");
        draw_rectangle(328, 341, 582, 413, false);
        draw_ellipse(328, 385, 582, 440, false);
        draw_ellipse(305, 349, 345, 379, false);
        draw_ellipse(565, 349, 605, 379, false);
        draw_set_color(make_color_rgb(105, 129, 124));
        draw_ellipse(328, 311, 582, 371, false);
        draw_set_color(cor_madeira);
        draw_ellipse(339, 320, 571, 361, false);
        draw_set_halign(fa_center);
        draw_set_color(cor_claro);
        draw_text(455, 333, string(preparo_item) + " na panela");
        draw_set_halign(fa_left);
        draw_set_color(cor_escuro);
        var acao_fogao = retirando ? "E: retire a panela" : "E: adicione o ingrediente";
        draw_text(292, 454, em_ponto ? acao_fogao : "Espere o marcador entrar na faixa verde");
        draw_roundrect(tempo_x, 478, tempo_x + tempo_largura, 497, false);
        draw_set_color(cor_verde);
        draw_rectangle(tempo_x + tempo_largura * 0.4, 478, tempo_x + tempo_largura * 0.825, 497, false);
        var marca_x = tempo_x + tempo_largura * (fogao_tempo / 2.0);
        draw_set_color(cor_ouro);
        draw_rectangle(marca_x - 2, 475, marca_x + 2, 500, false);
        draw_set_color(cor_escuro);
        draw_text(292, 516, retirando ? "Todos os ingredientes ja estao na panela." : "Selecionado: " + fogao_opcoes[fogao_escolha]);
        draw_text(292, 545, "Setas: trocar ingrediente   |   ESC: sair");
        draw_text(292, 574, mensagem_preparo);

        draw_set_color(cor_painel);
        draw_text_transformed(687, 271, "ORDEM DO PREPARO", 1.1, 1.1, 0);
        for (var ordem = 0; ordem <= array_length(preparo_ingredientes); ordem++) {
            var item_y = 302 + ordem * 24;
            var passo = ordem == array_length(preparo_ingredientes) ? "Retirar panela" : preparo_ingredientes[ordem];
            if (ordem == preparo_item) {
                draw_set_color(make_color_rgb(207, 232, 193));
                draw_roundrect(681, item_y - 2, 993, item_y + 19, false);
            }
            draw_set_color(ordem < preparo_item ? cor_verde : cor_escuro);
            draw_text(692, item_y, string(ordem + 1) + ". " + passo);
        }
        draw_set_color(cor_painel);
        draw_text(692, 522, "1. Escolha o ingrediente destacado.");
        draw_text(692, 546, "2. Na faixa verde, pressione E.");
        draw_text(692, 570, "3. Repita. No fim, use E no verde");
        draw_text(709, 589, "para retirar a panela.");
    }
}

// -------------------------------------------------------------
// 14. FICHA NUTRICIONAL DO PRATO
// -------------------------------------------------------------
if (ficha_ativa) {
    var fonte_ficha_anterior = draw_get_font();
    if (fonte_quiz != -1) draw_set_font(fonte_quiz);
    var ficha_direita = 1150;
    draw_set_alpha(0.7);
    draw_set_color(cor_escuro);
    draw_rectangle(0, 157, W, 637, false);
    draw_set_alpha(1);
    draw_set_color(make_color_rgb(27, 76, 57));
    draw_roundrect(130, 165, ficha_direita, 634, false);
    draw_set_color(cor_ouro);
    draw_roundrect(130, 165, ficha_direita, 634, true);
    draw_set_valign(fa_top);

    // Titulo e nome da receita
    draw_set_halign(fa_center);
    draw_set_color(cor_ouro);
    draw_text_transformed(W / 2, 176, "FICHA NUTRICIONAL", 1.5, 1.5, 0);
    draw_set_color(c_white);
    draw_text(W / 2, 206, ficha_nome);

    // Desenha texto completo dentro de uma celula, com escala adaptativa.
    var ficha_celula = function(_x, _y, _w, _h, _txt, _max_scale, _wrap) {
        var _sep = max(1, string_height("Ag"));
        var _tw = max(1, _wrap ? string_width_ext(_txt, _sep, _w / _max_scale) : string_width(_txt));
        var _th = max(1, _wrap ? string_height_ext(_txt, _sep, _w / _max_scale) : string_height(_txt));
        var _scale = min(_max_scale, _w / _tw, _h / _th);
        if (_wrap) draw_text_ext_transformed(_x, _y + (_h - _th * _scale) / 2, _txt, _sep, _w / _max_scale, _scale, _scale, 0);
        else draw_text_transformed(_x, _y + (_h - _th * _scale) / 2, _txt, _scale, _scale, 0);
    };

    // Total de calorias + grupos alimentares presentes.
    draw_set_halign(fa_left);
    draw_set_color(make_color_rgb(137, 230, 155));
    ficha_celula(150, 230, 275, 26, string(ficha_total_kcal) + " kcal no prato", 1.15, false);
    var chip_total = 0;
    var chip_count = 0;
    for (var cg = 0; cg < array_length(beneficios_grupos); cg++) {
        var chip_g = beneficios_grupos[cg].grupo;
        if (!array_contains(ficha_grupos, chip_g)) continue;
        var chip_txt = string_upper(string_char_at(chip_g, 1)) + string_delete(chip_g, 1, 1);
        chip_total += string_width(chip_txt);
        chip_count++;
    }
    var chip_scale = min(0.85, (690 - chip_count * 18) / max(1, chip_total));
    var chip_x = 435;
    for (var cg = 0; cg < array_length(beneficios_grupos); cg++) {
        var chip_g = beneficios_grupos[cg].grupo;
        if (!array_contains(ficha_grupos, chip_g)) continue;
        var chip_txt = string_upper(string_char_at(chip_g, 1)) + string_delete(chip_g, 1, 1);
        var chip_w = string_width(chip_txt) * chip_scale + 12;
        draw_set_color(make_color_rgb(52, 110, 84));
        draw_roundrect(chip_x, 234, chip_x + chip_w, 256, false);
        draw_set_color(c_white);
        ficha_celula(chip_x + 6, 235, chip_w - 12, 20, chip_txt, chip_scale, false);
        chip_x += chip_w + 6;
    }

    // Tabela: quatro colunas com margens independentes e linhas adaptativas.
    draw_set_color(cor_ouro);
    ficha_celula(150, 262, 154, 22, "INGREDIENTE", 0.9, false);
    ficha_celula(315, 262, 58, 22, "KCAL", 0.9, false);
    ficha_celula(385, 262, 313, 22, "NUTRIENTES", 0.9, false);
    ficha_celula(710, 262, 415, 22, "BENEFICIOS", 0.9, false);
    draw_line(150, 284, ficha_direita - 20, 284);
    var ficha_n = array_length(ficha_itens);
    var ficha_linha_h = min(46, 210 / max(1, ficha_n));
    for (var fi = 0; fi < ficha_n; fi++) {
        var it_f = ficha_itens[fi];
        var ry = 288 + fi * ficha_linha_h;
        if (fi mod 2 == 0) {
            draw_set_alpha(0.25);
            draw_set_color(cor_escuro);
            draw_rectangle(146, ry, ficha_direita - 16, ry + ficha_linha_h, false);
            draw_set_alpha(1);
        }
        draw_set_color(c_white);
        ficha_celula(150, ry + 2, 154, ficha_linha_h - 4, it_f.nome, 0.88, true);
        draw_set_color(make_color_rgb(137, 230, 155));
        ficha_celula(315, ry + 2, 58, ficha_linha_h - 4, string(it_f.kcal), 0.88, false);
        draw_set_color(make_color_rgb(220, 230, 215));
        ficha_celula(385, ry + 2, 313, ficha_linha_h - 4, it_f.nutrientes, 0.88, true);
        draw_set_color(c_white);
        ficha_celula(710, ry + 2, 415, ficha_linha_h - 4, it_f.beneficio, 0.88, true);
    }

    // Beneficios dos grupos, em duas colunas sem sobreposicao.
    draw_set_color(cor_ouro);
    ficha_celula(150, 500, 975, 20, "O QUE ESTE PRATO OFERECE:", 0.95, false);
    var lin_g = 0;
    for (var bg = 0; bg < array_length(beneficios_grupos); bg++) {
        if (!array_contains(ficha_grupos, beneficios_grupos[bg].grupo)) continue;
        var col_g = lin_g div 4;
        var row_g = lin_g mod 4;
        draw_set_color(c_white);
        ficha_celula(150 + col_g * 495, 522 + row_g * 20, 480, 19, beneficios_grupos[bg].texto, 0.85, false);
        lin_g++;
    }

    // Dica e comando possuem areas independentes.
    draw_set_color(cor_ouro);
    ficha_celula(150, 602, 675, 26, ficha_veredito, 0.85, true);
    draw_set_color(c_white);
    ficha_celula(840, 602, 285, 26, jogo_concluido ? "ENTER / E: ver final" : "ENTER / E: continuar", 0.9, false);
    draw_set_halign(fa_left);
    draw_set_font(fonte_ficha_anterior);
}

// -------------------------------------------------------------
// AVISO DA CHEFE SOFIA: reprovado no desafio final
// -------------------------------------------------------------
if (final_aviso_ativo) {
    draw_set_alpha(0.8);
    draw_set_color(c_black);
    draw_rectangle(0, 0, W, 720, false);
    draw_set_alpha(1);
    var aviso_x1 = 170, aviso_y1 = 130, aviso_x2 = 1110, aviso_y2 = 590;
    draw_set_color(make_color_rgb(113, 38, 42));
    draw_roundrect(aviso_x1, aviso_y1, aviso_x2, aviso_y2, false);
    draw_set_color(cor_painel);
    draw_roundrect(aviso_x1 + 6, aviso_y1 + 6, aviso_x2 - 6, aviso_y2 - 6, false);
    if (final_aviso_sprite != -1) draw_sprite_ext(final_aviso_sprite, 0, aviso_x1 + 170, aviso_y2 - 45, 4, 4, 0, c_white, 1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(cor_ouro);
    draw_text_transformed(aviso_x1 + 340, aviso_y1 + 35, "DESAFIO FINAL REPROVADO", 1.5, 1.5, 0);
    draw_set_color(make_color_rgb(255, 180, 162));
    draw_text(aviso_x1 + 340, aviso_y1 + 95, "CHEFE SOFIA:");
    draw_set_color(c_white);
    draw_text_ext(aviso_x1 + 340, aviso_y1 + 130, "Você ainda não está preparado para se tornar um Chef. Na hora decisiva, um erro é o bastante para perder a cozinha.", 26, 540);
    draw_text_ext(aviso_x1 + 340, aviso_y1 + 235, "Você voltará ao cargo de " + final_aviso_cargo_novo + ". Treine nas missões, recupere o cargo de " + final_aviso_cargo_exigido + " e volte para refazer o desafio final.", 26, 540);
    draw_set_color(cor_ouro);
    draw_text(aviso_x1 + 340, aviso_y2 - 60, "ENTER  Continuar");
}

// Restaura o estado de desenho
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
