/// @description Inicializa o video de abertura

abertura_finalizando = false;

finalizar_abertura = function() {
    if (abertura_finalizando) return;
    abertura_finalizando = true;
    video_close();
    room_goto(rm_cozinha);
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

video_open("abertura_sabor_de_saber.mp4");

// Reproduz apenas uma vez
video_enable_loop(false);

// Volume em 80%
video_set_volume(0.8);
