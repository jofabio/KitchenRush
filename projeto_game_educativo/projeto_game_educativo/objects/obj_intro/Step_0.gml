// Permite pular o video pelo teclado ou pelo botao na tela.

if (keyboard_check_pressed(vk_escape)
    || (mouse_check_button_pressed(mb_left) && cursor_sobre_botao_pular(limites_botao_pular()))) {
    finalizar_video();
}
