/// @description Inicializa o video de abertura ou de encerramento

exibindo_video_final = variable_global_exists("reproduzir_video_final") && global.reproduzir_video_final;
global.reproduzir_video_final = false;
video_finalizando = false;

finalizar_video = function() {
    if (video_finalizando) return;
    video_finalizando = true;
    video_close();
    room_goto(exibindo_video_final ? rm_menu : rm_cozinha);
};

limites_botao_pular = function() {
    var direita = display_get_gui_width() - 24;
    var base = display_get_gui_height() - 24;
    return { x1: direita - 200, y1: base - 44, x2: direita, y2: base };
};

cursor_sobre_botao_pular = function(_limites) {
    return point_in_rectangle(
        device_mouse_x_to_gui(0), device_mouse_y_to_gui(0),
        _limites.x1, _limites.y1, _limites.x2, _limites.y2
    );
};

var arquivo_video = exibindo_video_final ? "final_mestres_do_sabor.mp4" : "abertura_sabor_de_saber.mp4";
video_open(arquivo_video);

// Reproduz apenas uma vez
video_enable_loop(false);

// Volume em 80%
video_set_volume((variable_global_exists("mudo") && global.mudo) ? 0 : 0.8);
