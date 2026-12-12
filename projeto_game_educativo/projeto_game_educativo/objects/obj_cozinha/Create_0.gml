/// KITCHENRUSH | CREATE | INTERFACE V3
/// A jogabilidade continua em coordenadas logicas 960 x 640.
/// Apenas o desenho foi expandido para um palco visual 1280 x 720.
/// Se houver outros objetos Draw GUI, reveja a ordem de desenho entre eles.

// Maximiza a GUI para cobrir TODA a janela (inclusive faixas pretas).
// O fator garante que as coordenadas virtuais sejam sempre 1280 x 720.

/// INICIALIZA O SORTEIO ALEATORIO
randomize();

// ==========================================
// SOM: musica de fundo e efeitos dos minigames
// ==========================================
audio_stop_all();
if (!variable_global_exists("vol_sfx")) global.vol_sfx = 1;
if (!variable_global_exists("vol_musica")) global.vol_musica = 1;
if (!variable_global_exists("mudo")) global.mudo = false;
audio_master_gain(global.mudo ? 0 : 1);

// Toca um efeito (volume 0..1, pitch 1 = normal).
tocar_som = function(_snd, _vol = 1, _pitch = 1) {
    var _id = audio_play_sound(_snd, 10, false);
    audio_sound_gain(_id, _vol * global.vol_sfx, 0);
    audio_sound_pitch(_id, _pitch);
    return _id;
};
// Para um som em loop e devolve -1 (marca "nao esta tocando").
parar_som = function(_id) {
    if (_id != -1) audio_stop_sound(_id);
    return -1;
};

som_fogo = -1;        // chama do fogao (minigame de proteinas)
som_chiado = -1;      // fritura quando a temperatura esta ideal
som_fervura = -1;     // agua fervendo (minigame de graos)
som_leite = -1;       // liquido sendo despejado (laticinios)
som_passo_tempo = 0;
som_moeda_atraso = 0;
som_alerta_ultimo = -1;
som_frango_na_zona = false;
som_montagem_idx = -1;
// Nota de cada seta (1 cima, 2 baixo, 3 esquerda, 4 direita) - escala pentatonica
som_pitch_seta = [1, 1.0, 1.26, 1.498, 1.682];

musica_cozinha = -1;
musica_asset_atual = -1;
musica_antiga = -1;
musica_antiga_ate = 0;
musica_entrada_ate = 0;
musica_volume_alvo = 0;

volume_musica_cozinha = function() {
    return (preparo_ativo ? 0.12 : 0.35) * global.vol_musica;
};

atualizar_musica_cozinha = function() {
    if (musica_antiga != -1 && current_time >= musica_antiga_ate) {
        musica_antiga = parar_som(musica_antiga);
    }

    // Atualiza apenas quando o volume mudar para preservar a transicao entre trilhas.
    var _volume = volume_musica_cozinha();
    if (musica_cozinha != -1 && _volume != musica_volume_alvo) {
        musica_volume_alvo = _volume;
        audio_sound_gain(musica_cozinha, _volume, max(350, musica_entrada_ate - current_time));
    }
};

// Chamada todo frame no fim do Step: sons continuos que dependem do estado do jogo.
atualizar_sons_minigames = function() {
    var _sfx = global.vol_sfx;

    // Musica mais baixa durante minigames, para os efeitos aparecerem
    atualizar_musica_cozinha();

    // PROTEINAS: fogo cresce e fica mais agudo com a temperatura; chiado na zona ideal
    if (frango_ativo) {
        var _p = clamp(frango_temperatura / 100, 0, 1);
        if (som_fogo == -1 || !audio_is_playing(som_fogo)) som_fogo = audio_play_sound(snd_fogo_loop, 5, true);
        audio_sound_gain(som_fogo, lerp(0.12, 1.0, _p) * _sfx, 80);
        audio_sound_pitch(som_fogo, lerp(0.75, 1.4, _p));

        var _na_zona = (frango_temperatura >= frango_zona_inicio && frango_temperatura <= frango_zona_fim);
        var _quente = (frango_temperatura > frango_zona_fim);
        if (som_chiado == -1 || !audio_is_playing(som_chiado)) {
            som_chiado = audio_play_sound(snd_chiado_loop, 5, true);
            audio_sound_gain(som_chiado, 0, 0);
        }
        audio_sound_gain(som_chiado, (_na_zona ? 0.9 : (_quente ? 0.5 : 0)) * _sfx, 150);
        audio_sound_pitch(som_chiado, _quente ? 1.2 : 1);

        // "ding" ao entrar na faixa ideal
        if (_na_zona && !som_frango_na_zona) tocar_som(snd_ding, 0.7);
        som_frango_na_zona = _na_zona;

        // bipe de aviso: grave = esta frio, agudo = esta quente demais
        if (frango_iniciou_aquecimento && !_na_zona && frango_fora_frames > 0
            && (frango_fora_frames mod (room_speed div 2)) == 1) {
            tocar_som(snd_alerta_tempo, 0.6, _quente ? 1.35 : 0.75);
        }
    } else {
        som_fogo = parar_som(som_fogo);
        som_chiado = parar_som(som_chiado);
        som_frango_na_zona = false;
    }

    // GRAOS: fervura aumenta ate o ponto de transbordar
    if (arroz_ativo) {
        var _a = clamp(arroz_progresso / 100, 0, 1);
        if (som_fervura == -1 || !audio_is_playing(som_fervura)) som_fervura = audio_play_sound(snd_fervura_loop, 5, true);
        audio_sound_gain(som_fervura, lerp(0.25, 1.0, _a) * _sfx, 80);
        audio_sound_pitch(som_fervura, lerp(0.85, 1.25, _a));
    } else {
        som_fervura = parar_som(som_fervura);
    }

    // LATICINIOS: som de despejar enquanto ESPACO esta pressionado
    if (leite_ativo && keyboard_check(vk_space) && leite_nivel < 100) {
        if (som_leite == -1 || !audio_is_playing(som_leite)) som_leite = audio_play_sound(snd_leite_loop, 5, true);
        audio_sound_gain(som_leite, 0.85 * _sfx, 60);
        audio_sound_pitch(som_leite, lerp(0.8, 1.4, clamp(leite_nivel / 100, 0, 1)));
    } else {
        som_leite = parar_som(som_leite);
    }

    // Ultimos 10 segundos da missao: tique a cada segundo
    if (missao_ativa && tempo_missao_rodando && tempo_restante_missao > 0 && tempo_restante_missao <= 10) {
        var _seg = ceil(tempo_restante_missao);
        if (_seg != som_alerta_ultimo) {
            som_alerta_ultimo = _seg;
            tocar_som(snd_alerta_tempo, 0.5, (_seg <= 3) ? 1.4 : 1);
        }
    } else {
        som_alerta_ultimo = -1;
    }

    // Moedas tocam um instante depois da fanfarra da missao
    if (som_moeda_atraso > 0) {
        som_moeda_atraso--;
        if (som_moeda_atraso <= 0) tocar_som(snd_moeda, 0.9);
    }

    // Passos do estagiario
    if (player_andando) {
        som_passo_tempo--;
        if (som_passo_tempo <= 0) {
            tocar_som(snd_passo, 0.45, random_range(0.85, 1.1));
            som_passo_tempo = 18;
        }
    } else {
        som_passo_tempo = 0;
    }
};

window_set_size(1280, 720);
display_set_gui_maximise(window_get_width() / 1280, window_get_height() / 720);

// Posicionamento do antigo mapa no novo palco visual.
// Colisoes, movimentacao e perguntas NAO precisam ser recalculadas.
ui_map_x = function(_x) { return 24 + (_x - 20) * (1232 / 920); };
ui_map_y = function(_y) { return 165 + (_y - 110) * (461 / 505); };

// Sprite opcional: importe spr_sacola.png como recurso 'spr_sacola'.
// Se ainda nao tiver sido importado, a interface usa um icone provisório.
sprite_sacola_hud = asset_get_index("spr_sacola");

// ========================================
// POSICAO DO JOGADOR
// ========================================

player_x = 480;
player_y = 500;

// ========================================
// SPRITES E ANIMACAO DO ESTAGIARIO
// ========================================

sprite_player = spr_player_baixo;

frame_player = 0;

anim_velocidade = 0.14;

player_andando = false;
vel = 3;
raio = 14;
xp = 0;
cargo = "Estagiario";
mensagem = "Chef: Bem-vindo! Aproxime-se de uma estacao e aperte E.";
pergunta_ativa = false;
pergunta = "";
opcoes = [];
correta = 0;
setor_atual = -1;
concluidos = array_create(6, false);
nomes = ["Frutas", "Verduras", "Graos", "Proteinas", "Laticinios", "Bebidas"];
questoes = [
    "Qual alimento e uma fonte de fibras?",
    "Qual habito ajuda a variar os micronutrientes?",
    "Qual opcao costuma ter mais fibras?",
    "Qual alimento e fonte vegetal de proteina?",
    "Qual informacao pode ser consultada no rotulo?",
    "Qual bebida e uma boa escolha para hidratacao diaria?"
];
respostas = [
    ["Maca com casca", "Refrigerante", "Bala"],
    ["Comer sempre a mesma verdura", "Variar os vegetais", "Evitar legumes"],
    ["Arroz integral", "Acucar refinado", "Bala"],
    ["Feijao", "Refrigerante", "Acucar"],
    ["Quantidade de sodio", "Cor da embalagem", "Marca mais bonita"],
    ["Agua", "Refrigerante", "Energetico"]
];
gabarito = [0, 1, 0, 0, 0, 0];
// Estacoes nas coordenadas logicas originais.
est_x = [105, 105, 855, 855, 400, 560];
est_y = [210, 365, 210, 365, 190, 190];


// KITCHENRUSH - SISTEMA DE COLISOES

// Cada obstaculo: [esquerda, topo, direita, baixo]
obstaculos = [
    // Frutas
    [45, 155, 165, 265],

    // Verduras
    [45, 310, 165, 420],

    // Graos
    [795, 155, 915, 265],

    // Proteinas
    [795, 310, 915, 420],

    // Laticinios
    [340, 135, 460, 245],

    // Bebidas
    [500, 135, 620, 245],

    // Geladeira
    [65, 460, 165, 580],

    // Bancada de preparo
    [350, 515, 610, 585],

    // Pia
    [625, 515, 755, 585],

    // Fogao
    [785, 460, 890, 570]
];



// MISSOES, INVENTARIO E BANCO NUTRICIONAL V3
// 0 frutas; 1 verduras; 2 graos; 3 proteinas; 4 laticinios; 5 bebidas
sacola = [];
ingredientes_coletados = 0;
indice_missao = 0;
missao_ativa = false;
missao_concluida = false;
jogo_concluido = false;

botao_menu = { x1: 525, y1: 78, x2: 705, y2: 120 };

mostrar_botao_menu = function() {
    return !ficha_ativa && !loja_aberta && !pergunta_ativa && !preparo_ativo && !selecao_ativa;
};

cursor_sobre_botao_menu = function() {
    return point_in_rectangle(
        device_mouse_x_to_gui(0), device_mouse_y_to_gui(0),
        botao_menu.x1, botao_menu.y1, botao_menu.x2, botao_menu.y2
    );
};
pergunta_ativa = false;
resultado_pergunta = "";
explicacao_resposta = "";
fonte_quiz = font_add("LiberationMono-Regular.ttf", 14, false, false, 32, 255);
selecao_ativa = false;
selecao_opcoes = [];
selecao_setor = -1;
indice_pergunta = -1;
indice_ingrediente_pendente = -1;
pergunta_bloqueio = 0;
mensagem_missao = "Fale com o Chef para iniciar a missao.";
perguntas_usadas = [];
perguntas_ultimas = []; // ultimo indice sorteado por estacao e nivel
frigorifico_verificado = false;
pia_concluida = false;
fogao_concluido = false;
feedback_nutricional = "";

banco_ingredientes = [
    { nome:"Arroz", setor:2, kcal:130, grupos:["carboidrato"] },
    { nome:"Frango", setor:3, kcal:165, grupos:["proteina"] },
    { nome:"Brocolis", setor:1, kcal:35, grupos:["vegetal"] },
    { nome:"Banana", setor:0, kcal:90, grupos:["fruta"] },
    { nome:"Leite", setor:4, kcal:120, grupos:["laticinio", "proteina"] },
    { nome:"Aveia", setor:2, kcal:115, grupos:["carboidrato", "fibra"] },
    { nome:"Peixe", setor:3, kcal:140, grupos:["proteina"] },
    { nome:"Batata", setor:1, kcal:90, grupos:["carboidrato"] },
    { nome:"Cenoura", setor:1, kcal:40, grupos:["vegetal"] },
    { nome:"Morango", setor:0, kcal:35, grupos:["fruta"] },
    { nome:"Iogurte", setor:4, kcal:100, grupos:["laticinio", "proteina"] },
    { nome:"Manga", setor:0, kcal:65, grupos:["fruta"] },
    { nome:"Laranja", setor:0, kcal:60, grupos:["fruta"] },
    { nome:"Arroz integral", setor:2, kcal:125, grupos:["carboidrato", "fibra"] },
    { nome:"Feijao", setor:2, kcal:90, grupos:["proteina", "fibra"] },
    { nome:"Ovo", setor:3, kcal:80, grupos:["proteina"] },
    { nome:"Tomate", setor:1, kcal:20, grupos:["vegetal"] },
    { nome:"Batata-doce", setor:1, kcal:110, grupos:["carboidrato"] },
    { nome:"Maca", setor:0, kcal:75, grupos:["fruta"] },
    { nome:"Abobrinha", setor:1, kcal:25, grupos:["vegetal"] },
    { nome:"Agua", setor:5, kcal:0, grupos:["bebida"] },
    { nome:"Suco de laranja", setor:5, kcal:110, grupos:["bebida"] },
    { nome:"Pepino", setor:1, kcal:15, grupos:["vegetal"] },
    { nome:"Lentilha", setor:2, kcal:110, grupos:["proteina", "fibra"] },
    { nome:"Queijo branco", setor:4, kcal:85, grupos:["laticinio", "proteina"] }
];


missoes = [
    {nome:"Refeicao equilibrada", nivel:"facil", preparo:"fogao", quantidade:3, livre:false, ingredientes:["Arroz", "Frango", "Agua"], requisitos:[], kcal_min:0, kcal_max:0, bonus:150, dica:"Colete arroz, frango e agua."},
    {nome:"Cafe da manha nutritivo", nivel:"facil", preparo:"", quantidade:3, livre:false, ingredientes:["Banana", "Leite", "Aveia"], requisitos:[], kcal_min:0, kcal_max:0, bonus:200, dica:"Fruta, laticinio e cereal."},
    {nome:"Almoco saudavel", nivel:"medio", preparo:"pia", quantidade:3, livre:false, ingredientes:["Peixe", "Batata", "Cenoura"], requisitos:[], kcal_min:0, kcal_max:0, bonus:250, dica:"Proteina, carboidrato e vegetal."},
    {nome:"Lanche energetico", nivel:"medio", preparo:"", quantidade:5, livre:false, ingredientes:["Morango", "Iogurte", "Aveia", "Banana", "Suco de laranja"], requisitos:[], kcal_min:0, kcal_max:0, bonus:300, dica:"Colete quatro alimentos e suco de laranja."},
    {nome:"Prato do Chef", nivel:"medio", preparo:"", quantidade:4, livre:false, ingredientes:["Frango", "Arroz", "Cenoura", "Feijao"], requisitos:[], kcal_min:0, kcal_max:0, bonus:400, dica:"Combine proteina, carboidrato e vegetal."},
    {nome:"Cafe tropical", nivel:"medio", preparo:"", quantidade:6, livre:false, ingredientes:["Manga", "Iogurte", "Aveia", "Morango", "Leite", "Suco de laranja"], requisitos:[], kcal_min:0, kcal_max:0, bonus:450, dica:"Combine cinco alimentos e suco de laranja."},
    {nome:"Prato da horta", nivel:"medio", preparo:"", quantidade:5, livre:false, ingredientes:["Peixe", "Arroz integral", "Cenoura", "Tomate", "Suco de laranja"], requisitos:[], kcal_min:0, kcal_max:0, bonus:475, dica:"Monte um prato de peixe com dois vegetais e suco."},
    {nome:"Almoco colorido", nivel:"dificil", preparo:"ambos", quantidade:5, livre:true, ingredientes:[], requisitos:["proteina", "carboidrato", "vegetal", "bebida"], kcal_min:320, kcal_max:550, bonus:500, dica:"Cinco ingredientes; proteina, carboidrato, vegetal e bebida."},
    {nome:"Desafio das calorias", nivel:"dificil", preparo:"ambos", quantidade:6, livre:true, ingredientes:[], requisitos:["proteina", "carboidrato", "vegetal", "bebida"], kcal_min:450, kcal_max:650, bonus:600, dica:"Seis ingredientes com bebida; respeite a faixa de energia."},
    {nome:"O grande desafio do Chef", nivel:"final", preparo:"ambos", quantidade:8, quantidade_min:7, livre:true, ingredientes:[], requisitos:["proteina", "carboidrato", "vegetal", "fruta", "laticinio", "bebida"], kcal_min:450, kcal_max:650, bonus:800, dica:"Use as 6 estacoes, so perguntas dificeis. Um erro reprova!"}
];


banco_perguntas = [
    {estacao:0, nivel:"facil", pergunta:"Qual fruta apresenta MENOS de 100 kcal em 100 g da parte comestível?", opcoes:["Coco seco", "Uva-passa", "Maçã fresca com casca", "Banana-passa"], correta:2, explicacao:"A maçã fresca tem bastante água. Por isso, 100 g da parte comestível fornecem menos de 100 kcal."},
    {estacao:0, nivel:"facil", pergunta:"Qual destas frutas normalmente tem MAIS de 200 kcal por 100 g?", opcoes:["Melancia fresca", "Mamão fresco", "Laranja fresca", "Uva-passa"], correta:3, explicacao:"A uva perde água ao secar. Na uva-passa, os açúcares ficam mais concentrados por 100 g."},
    {estacao:0, nivel:"facil", pergunta:"Qual fruta costuma ter MENOS calorias por 100 g?", opcoes:["Abacate fresco", "Coco seco", "Melancia fresca", "Banana-passa"], correta:2, explicacao:"A melancia tem muita água e poucos nutrientes que fornecem energia por 100 g."},
    {estacao:0, nivel:"facil", pergunta:"Ao preparar uma salada de frutas, qual cuidado é importante?", opcoes:["Não lavar as mãos", "Deixar cortadas ao sol", "Usar utensílio sujo", "Higienizar as frutas"], correta:3, explicacao:"Higienizar as frutas reduz o risco de levar sujeira e microrganismos para a salada."},
    {estacao:0, nivel:"facil", pergunta:"Qual opção tende a preservar mais fibras da laranja?", opcoes:["Comer a fruta inteira", "Coar o suco", "Usar refrigerante", "Filtrar toda a polpa"], correta:0, explicacao:"Ao comer a laranja inteira, você aproveita também o bagaço, que contém fibras."},
    {estacao:0, nivel:"medio", pergunta:"Qual fruta geralmente concentra MAIS carboidratos por 100 g?", opcoes:["Melancia fresca", "Morango fresco", "Uva-passa", "Mamão fresco"], correta:2, explicacao:"Ao secar a uva, retira-se parte da água. Isso concentra os carboidratos por 100 g."},
    {estacao:0, nivel:"medio", pergunta:"Qual opção costuma fornecer MAIS fibras por 100 g?", opcoes:["Suco de maçã coado", "Suco de laranja coado", "Água de coco", "Coco seco"], correta:3, explicacao:"O coco seco mantém a polpa, que contém fibras. Coar um suco retira boa parte delas."},
    {estacao:0, nivel:"medio", pergunta:"Qual fruta fresca geralmente tem MENOS energia por 100 g?", opcoes:["Banana fresca", "Abacate fresco", "Melancia fresca", "Uva-passa"], correta:2, explicacao:"A melancia tem mais água e menos calorias por 100 g que a banana e o abacate."},
    {estacao:0, nivel:"medio", pergunta:"Como aproveitar a doçura de uma banana madura em uma vitamina?", opcoes:["Evitar açúcar extra", "Adicionar calda", "Misturar refrigerante", "Adicionar xarope"], correta:0, explicacao:"A banana madura já fornece doçura à vitamina, permitindo que você dispense o açúcar extra."},
    {estacao:0, nivel:"medio", pergunta:"Qual escolha costuma favorecer a saciedade pelo teor de fibra?", opcoes:["Suco filtrado", "Fruta inteira com casca comestível", "Refresco adoçado", "Xarope de frutas"], correta:1, explicacao:"A fruta inteira com casca comestível preserva fibras que ajudam a prolongar a saciedade."},
    {estacao:0, nivel:"dificil", pergunta:"Qual fruta se destaca por ter MAIS gorduras totais por 100 g?", opcoes:["Abacate fresco", "Melancia fresca", "Morango fresco", "Laranja fresca"], correta:0, explicacao:"Entre as opções, o abacate se destaca por conter mais gordura na mesma quantidade de fruta."},
    {estacao:0, nivel:"dificil", pergunta:"Em 100 g, qual produto de fruta tende a ter MAIOR densidade energética?", opcoes:["Morango fresco", "Suco de laranja sem açúcar", "Uva-passa", "Maçã fresca"], correta:2, explicacao:"Quando a uva seca, há menos água e mais açúcares por 100 g. Por isso, a uva-passa é mais calórica."},
    {estacao:0, nivel:"dificil", pergunta:"Um lanche de 300 kcal recebe duas porções de morango de 35. Total?", opcoes:["370 kcal", "335 kcal", "365 kcal", "400 kcal"], correta:0, explicacao:"As duas porções acrescentam 70 kcal. Somadas às 300 kcal do lanche, dão 370 kcal."},
    {estacao:0, nivel:"dificil", pergunta:"Qual prática reduz o escurecimento de frutas cortadas sem substituir a higiene?", opcoes:["Deixar no calor", "Reduzir contato com ar", "Expor por horas ao sol", "Usar utensílio sujo"], correta:1, explicacao:"Diminuir o contato com o ar retarda a reação que escurece a fruta cortada."},
    {estacao:0, nivel:"dificil", pergunta:"Uma pessoa precisa aumentar fibras. Qual troca faz mais sentido?", opcoes:["Maçã com casca por xarope", "Fruta inteira por refrigerante", "Suco coado por fruta inteira", "Fruta por água apenas"], correta:2, explicacao:"A fruta inteira mantém a polpa e outras partes fibrosas que costumam ficar no coador."},
    {estacao:1, nivel:"facil", pergunta:"Qual vegetal cru costuma ter MENOS de 30 kcal por 100 g?", opcoes:["Batata-doce crua", "Mandioca crua", "Cenoura crua", "Pepino cru"], correta:3, explicacao:"O pepino cru é rico em água. Uma porção de 100 g costuma ter menos de 30 kcal."},
    {estacao:1, nivel:"facil", pergunta:"Qual vegetal geralmente fornece MAIS energia por 100 g?", opcoes:["Alface crua", "Pepino cru", "Mandioca crua", "Tomate cru"], correta:2, explicacao:"Entre as opções, a mandioca fornece mais energia pela quantidade de amido que armazena na raiz."},
    {estacao:1, nivel:"facil", pergunta:"Qual destes alimentos é fonte vegetal de betacaroteno?", opcoes:["Cenoura crua", "Pepino sem casca", "Alface americana", "Cogumelo branco"], correta:0, explicacao:"A cenoura contém betacaroteno, pigmento alaranjado que o corpo pode usar para produzir vitamina A."},
    {estacao:1, nivel:"facil", pergunta:"Tomate e brócolis podem contribuir principalmente com qual grupo?", opcoes:["Vitaminas e minerais", "Álcool", "Cafeína", "Gordura trans industrial"], correta:0, explicacao:"Tomate e brócolis contribuem com vitaminas, como a vitamina C, e minerais, como o potássio."},
    {estacao:1, nivel:"facil", pergunta:"Qual atitude aumenta a variedade de vegetais no prato?", opcoes:["Usar sempre o mesmo vegetal", "Combinar verduras de tipos diferentes", "Retirar os legumes", "Usar apenas sal"], correta:1, explicacao:"Combinar verduras de tipos diferentes aumenta a variedade de vegetais no mesmo prato."},
    {estacao:1, nivel:"medio", pergunta:"Qual alimento costuma ter MAIS amido por 100 g?", opcoes:["Tomate cru", "Batata crua", "Pepino cru", "Alface crua"], correta:1, explicacao:"A batata armazena energia na forma de amido e contém mais dele que as outras opções."},
    {estacao:1, nivel:"medio", pergunta:"Qual vegetal, em 100 g, tende a ter MENOS calorias?", opcoes:["Batata-doce cozida", "Inhame cozido", "Mandioca cozida", "Alface crua"], correta:3, explicacao:"A alface crua contém muita água e menos amido que as raízes e os tubérculos listados."},
    {estacao:1, nivel:"medio", pergunta:"Qual preparo geralmente ajuda a conservar textura de vegetais?", opcoes:["Cozimento controlado", "Fervura muito prolongada", "Deixar fora da geladeira", "Aquecer até carbonizar"], correta:0, explicacao:"Controlar o tempo de cozimento ajuda a parar no ponto certo e evita que os vegetais fiquem moles demais."},
    {estacao:1, nivel:"medio", pergunta:"Cenoura tem 40 kcal e brócolis 35. Qual total das porções?", opcoes:["65 kcal", "75 kcal", "85 kcal", "95 kcal"], correta:1, explicacao:"As duas porções somam 75 kcal: 40 da cenoura mais 35 do brócolis."},
    {estacao:1, nivel:"medio", pergunta:"Para uma refeição mais diversa, qual inclusão é mais apropriada?", opcoes:["Mais açúcar", "Apenas sal", "Cenoura e abobrinha", "Só água"], correta:2, explicacao:"Cenoura e abobrinha acrescentam dois vegetais diferentes à refeição, com sabores e texturas próprios."},
    {estacao:1, nivel:"dificil", pergunta:"Qual vegetal geralmente tem MAIS carboidratos por 100 g?", opcoes:["Abobrinha crua", "Mandioca cozida", "Tomate cru", "Pepino cru"], correta:1, explicacao:"A mandioca é rica em amido, um carboidrato que está presente em menor quantidade nas outras opções."},
    {estacao:1, nivel:"dificil", pergunta:"Entre 100 g destes alimentos, qual tende a oferecer MAIS energia?", opcoes:["Brócolis cozido sem óleo", "Cenoura cozida sem óleo", "Batata-doce cozida sem óleo", "Alface crua"], correta:2, explicacao:"A batata-doce concentra mais amido que os outros vegetais listados e tende a fornecer mais energia."},
    {estacao:1, nivel:"dificil", pergunta:"Se a meta exige dois vegetais diferentes, qual combinação atende?", opcoes:["Arroz e batata", "Brócolis e cenoura", "Frango e peixe", "Banana e leite"], correta:1, explicacao:"Brócolis e cenoura são dois vegetais diferentes e atendem juntos à meta da missão."},
    {estacao:1, nivel:"dificil", pergunta:"Qual consequência é possível ao cozinhar vegetais por tempo excessivo em água?", opcoes:["Aumento certo de fibra", "Criação de proteína animal", "Perda de nutrientes solúveis", "Ausência de alteração"], correta:2, explicacao:"Parte das vitaminas solúveis em água pode passar do vegetal para a água do cozimento."},
    {estacao:1, nivel:"dificil", pergunta:"Um prato de 590 kcal recebe brócolis 35 e tomate 20. Qual total?", opcoes:["655 kcal", "625 kcal", "635 kcal", "645 kcal"], correta:3, explicacao:"Some as 590 kcal do prato, as 35 do brócolis e as 20 do tomate. O total é 645 kcal."},
    {estacao:2, nivel:"facil", pergunta:"Qual alimento costuma fornecer MAIS energia por 100 g?", opcoes:["Arroz branco cozido", "Aveia em flocos seca", "Arroz integral cozido", "Milho verde cozido"], correta:1, explicacao:"A aveia em flocos seca tem pouca água. Por isso, concentra mais energia por 100 g que as opções cozidas."},
    {estacao:2, nivel:"facil", pergunta:"Qual destes grãos costuma ter MAIS fibras por 100 g na forma seca?", opcoes:["Arroz branco polido cru", "Aveia em flocos", "Amido de milho", "Farinha de arroz refinada"], correta:1, explicacao:"A aveia em flocos preserva fibras do grão, que aparecem em menor quantidade nos produtos refinados da lista."},
    {estacao:2, nivel:"facil", pergunta:"Qual alimento tem MENOS de 200 kcal por 100 g?", opcoes:["Aveia em flocos seca", "Arroz branco cru", "Macarrão seco", "Arroz branco cozido sem óleo"], correta:3, explicacao:"O arroz absorve água ao cozinhar. Assim, 100 g de arroz cozido têm menos calorias do que 100 g de arroz cru."},
    {estacao:2, nivel:"facil", pergunta:"Qual ingrediente é conhecido pelo teor de fibras solúveis?", opcoes:["Açúcar refinado", "Aveia", "Sal", "Água"], correta:1, explicacao:"A aveia contém betaglucanas, um tipo de fibra solúvel."},
    {estacao:2, nivel:"facil", pergunta:"No preparo de grãos secos, qual atitude é adequada?", opcoes:["Usar panela suja", "Deixar sem água no fogo", "Observar tempo e água de cozimento", "Ignorar conservação"], correta:2, explicacao:"Controlar a quantidade de água e o tempo de cozimento ajuda os grãos a chegar à textura desejada."},
    {estacao:2, nivel:"medio", pergunta:"Qual opção, em 100 g, costuma ter MAIS água e MENOS energia?", opcoes:["Arroz branco cru", "Aveia em flocos", "Arroz branco cozido", "Farinha de trigo"], correta:2, explicacao:"O arroz absorve água durante o cozimento. Isso aumenta a umidade e reduz a energia por 100 g."},
    {estacao:2, nivel:"medio", pergunta:"Qual produto tende a ter MENOS fibras por 100 g?", opcoes:["Farelo de trigo", "Aveia em flocos", "Arroz branco polido", "Farinha de trigo integral"], correta:2, explicacao:"No polimento do arroz, são removidas camadas externas do grão que contêm fibras."},
    {estacao:2, nivel:"medio", pergunta:"Qual alimento, em 100 g, geralmente fornece MAIS energia?", opcoes:["Arroz branco cozido", "Aveia em flocos seca", "Milho verde cozido", "Arroz integral cozido"], correta:1, explicacao:"Nos alimentos cozidos da lista, parte do peso vem da água. A aveia seca concentra mais energia por 100 g."},
    {estacao:2, nivel:"medio", pergunta:"Por que cozinhar bem o feijão é importante?", opcoes:["Adiciona cafeína", "Elimina toda proteína", "Melhora a digestibilidade e segurança", "Dispensa higiene"], correta:2, explicacao:"O cozimento amolece os grãos e reduz compostos presentes no feijão cru, como as lectinas."},
    {estacao:2, nivel:"medio", pergunta:"Qual combinação inclui cereal e leguminosa?", opcoes:["Banana e manga", "Leite e queijo", "Peixe e ovo", "Arroz e feijão"], correta:3, explicacao:"O arroz é um cereal. O feijão é uma leguminosa."},
    {estacao:2, nivel:"dificil", pergunta:"Qual substituição geralmente AUMENTA as fibras de um prato?", opcoes:["Arroz integral por arroz branco", "Arroz branco por arroz integral", "Aveia por amido de milho", "Feijão por macarrão refinado"], correta:1, explicacao:"O arroz integral conserva o farelo, uma parte do grão que contém fibras."},
    {estacao:2, nivel:"dificil", pergunta:"Comparando 100 g de cada produto, qual é normalmente MAIS calórico?", opcoes:["Arroz integral cozido", "Milho verde cozido", "Aveia em flocos seca", "Arroz branco cozido"], correta:2, explicacao:"A aveia seca tem menos água do que as opções cozidas e, por isso, fornece mais energia por 100 g."},
    {estacao:2, nivel:"dificil", pergunta:"Arroz 130 kcal e feijão 90 kcal. Duas porções de cada somam:", opcoes:["460 kcal", "420 kcal", "440 kcal", "480 kcal"], correta:2, explicacao:"Uma porção de cada soma 220 kcal. Duas porções de cada somam 440 kcal."},
    {estacao:2, nivel:"dificil", pergunta:"Qual vantagem nutricional pode haver na combinação de arroz e feijão?", opcoes:["Ausência de fibras", "Eliminação total de carboidratos", "Formação de cafeína", "Complementaridade de aminoácidos"], correta:3, explicacao:"Arroz e feijão oferecem aminoácidos em proporções diferentes. Na combinação, eles se complementam."},
    {estacao:2, nivel:"dificil", pergunta:"Se a meta é incluir proteína vegetal e fibra, qual grão escolher?", opcoes:["Lentilha", "Arroz branco isolado", "Açúcar refinado", "Sal de cozinha"], correta:0, explicacao:"A lentilha é uma leguminosa que fornece tanto proteína vegetal quanto fibras."},
    {estacao:3, nivel:"facil", pergunta:"Qual alimento geralmente tem MAIS proteína por 100 g?", opcoes:["Peito de frango grelhado", "Arroz branco cozido", "Tomate cru", "Batata cozida"], correta:0, explicacao:"O peito de frango grelhado fornece mais proteína por 100 g que o arroz, o tomate e a batata."},
    {estacao:3, nivel:"facil", pergunta:"Qual opção costuma ter MENOS de 5 g de proteína por 100 g?", opcoes:["Peito de frango grelhado", "Ovo cozido", "Peixe grelhado", "Batata cozida"], correta:3, explicacao:"A batata fornece principalmente carboidratos e costuma ter menos de 5 g de proteína por 100 g."},
    {estacao:3, nivel:"facil", pergunta:"Qual alimento normalmente tem MAIS gordura por 100 g?", opcoes:["Peito de frango sem pele grelhado", "Bacalhau cozido", "Bacon frito", "Tilápia grelhada"], correta:2, explicacao:"O bacon vem de um corte com bastante gordura, por isso tende a ter mais gordura que as outras opções."},
    {estacao:3, nivel:"facil", pergunta:"Qual alternativa também pode fornecer proteína de origem vegetal?", opcoes:["Sal", "Refrigerante", "Lentilha", "Açúcar"], correta:2, explicacao:"A lentilha é uma leguminosa e fornece proteína de origem vegetal."},
    {estacao:3, nivel:"facil", pergunta:"Qual destas opções é uma fonte de proteína animal?", opcoes:["Laranja", "Arroz branco", "Batata", "Peixe"], correta:3, explicacao:"O peixe é uma fonte de proteína de origem animal."},
    {estacao:3, nivel:"medio", pergunta:"Qual preparo tende a aumentar MAIS as calorias do frango por 100 g?", opcoes:["Frango cozido sem óleo", "Frango grelhado sem óleo", "Frango empanado e frito", "Frango feito no vapor"], correta:2, explicacao:"O empanado pode absorver óleo durante a fritura, o que aumenta as calorias do preparo."},
    {estacao:3, nivel:"medio", pergunta:"Qual alimento costuma ter MAIS proteína por 100 g?", opcoes:["Ovo cozido", "Peito de frango grelhado", "Arroz cozido", "Feijão cozido"], correta:1, explicacao:"Por 100 g, o peito de frango grelhado costuma fornecer mais proteína que as outras opções."},
    {estacao:3, nivel:"medio", pergunta:"Frango 165 kcal e ovo 80 kcal formam uma refeição de:", opcoes:["255 kcal", "235 kcal", "245 kcal", "265 kcal"], correta:2, explicacao:"A refeição soma 245 kcal: 165 do frango mais 80 do ovo."},
    {estacao:3, nivel:"medio", pergunta:"Qual prática evita contato cruzado ao preparar peixe e salada?", opcoes:["Deixar tudo em temperatura ambiente", "Usar a mesma tábua sem lavar", "Guardar juntos sem proteção", "Utensílios higienizados e separados"], correta:3, explicacao:"Utensílios limpos e separados ajudam a impedir que microrganismos do peixe cru passem para a salada."},
    {estacao:3, nivel:"medio", pergunta:"Ao substituir frango por peixe na receita, qual grupo permanece presente?", opcoes:["Proteínas", "Frutas", "Grãos", "Bebidas"], correta:0, explicacao:"Frango e peixe fornecem proteínas e ocupam o mesmo grupo na receita do jogo."},
    {estacao:3, nivel:"dificil", pergunta:"Qual alimento em geral concentra MAIS gordura saturada por 100 g?", opcoes:["Peito de frango sem pele grelhado", "Tilápia cozida", "Bacon frito", "Clara de ovo cozida"], correta:2, explicacao:"O bacon frito costuma conter mais gordura saturada que os cortes magros e a clara de ovo da lista."},
    {estacao:3, nivel:"dificil", pergunta:"Qual fonte animal tende a fornecer MAIS proteína por 100 g de alimento pronto?", opcoes:["Leite integral", "Iogurte natural", "Peito de frango grelhado", "Ovo cozido"], correta:2, explicacao:"Entre as opções, o peito de frango grelhado concentra mais proteína por 100 g do alimento pronto."},
    {estacao:3, nivel:"dificil", pergunta:"Uma porção de peixe tem 140 kcal. Uma e meia fornece:", opcoes:["240 kcal", "190 kcal", "220 kcal", "210 kcal"], correta:3, explicacao:"Meia porção fornece 70 kcal. Uma porção e meia soma 140 + 70 = 210 kcal."},
    {estacao:3, nivel:"dificil", pergunta:"Qual grupo pode substituir carne para oferecer proteína vegetal?", opcoes:["Leguminosas como feijão e lentilha", "Refrigerantes comuns", "Óleos isolados", "Sal refinado"], correta:0, explicacao:"Feijão e lentilha são leguminosas que fornecem proteína de origem vegetal."},
    {estacao:3, nivel:"dificil", pergunta:"Qual conduta mais reduz a contaminação cruzada ao manipular frango cru?", opcoes:["Reutilizar faca na salada", "Higienizar mãos e utensílios depois", "Lavar carne e espalhar respingos", "Deixar cru ao lado do prato pronto"], correta:1, explicacao:"As mãos e os utensílios podem transferir microrganismos do frango cru para outros alimentos."},
    {estacao:4, nivel:"facil", pergunta:"Qual laticínio costuma ter MENOS gordura por 100 g?", opcoes:["Creme de leite", "Queijo parmesão", "Leite desnatado", "Manteiga"], correta:2, explicacao:"No desnatamento, parte da gordura do leite é retirada. Por isso, ele tem menos gordura que as outras opções."},
    {estacao:4, nivel:"facil", pergunta:"Qual destes laticínios costuma ter MAIS proteína por 100 g?", opcoes:["Leite integral", "Iogurte natural tradicional", "Queijo parmesão", "Creme de leite"], correta:2, explicacao:"Como tem menos água que os outros laticínios da lista, o parmesão concentra mais proteína por 100 g."},
    {estacao:4, nivel:"facil", pergunta:"Qual alimento geralmente tem MAIS de 300 kcal por 100 g?", opcoes:["Leite desnatado", "Iogurte natural", "Leite integral", "Queijo parmesão"], correta:3, explicacao:"O parmesão tem pouca água e concentra gordura e proteína, o que eleva a energia por 100 g."},
    {estacao:4, nivel:"facil", pergunta:"Qual cuidado é importante com leite aberto e perecível?", opcoes:["Misturar a carne crua", "Deixar ao sol", "Guardar destampado no calor", "Refrigerar conforme orientação"], correta:3, explicacao:"Depois de aberto, manter o leite perecível refrigerado conforme o rótulo ajuda a conservar o produto."},
    {estacao:4, nivel:"facil", pergunta:"A lactose é um tipo de:", opcoes:["Açúcar do leite", "Gordura trans", "Mineral", "Vitamina"], correta:0, explicacao:"A lactose é o açúcar naturalmente presente no leite."},
    {estacao:4, nivel:"medio", pergunta:"Qual produto tende a ter MENOS calorias por 100 g?", opcoes:["Manteiga", "Queijo parmesão", "Leite desnatado", "Creme de leite"], correta:2, explicacao:"O leite desnatado conserva bastante água e tem pouca gordura, o que reduz as calorias por 100 g."},
    {estacao:4, nivel:"medio", pergunta:"Qual opção costuma apresentar MAIS cálcio por 100 g?", opcoes:["Leite integral", "Iogurte natural", "Creme de leite", "Queijo parmesão"], correta:3, explicacao:"O parmesão costuma concentrar mais cálcio por 100 g que o leite, o iogurte natural e o creme de leite."},
    {estacao:4, nivel:"medio", pergunta:"Qual laticínio tem MAIS gordura total por 100 g?", opcoes:["Leite desnatado", "Iogurte natural desnatado", "Leite integral", "Manteiga"], correta:3, explicacao:"A manteiga é feita a partir da gordura do leite e contém mais gordura por 100 g que as outras opções."},
    {estacao:4, nivel:"medio", pergunta:"Qual diferença existe entre intolerância à lactose e alergia ao leite?", opcoes:["Envolvem mecanismos distintos", "São sempre a mesma condição", "Não exigem leitura do rótulo", "Só existem em adultos"], correta:0, explicacao:"A intolerância envolve dificuldade de digerir a lactose. A alergia envolve reação do sistema imune a proteínas do leite."},
    {estacao:4, nivel:"medio", pergunta:"Por que produtos lácteos perecíveis exigem cadeia de frio?", opcoes:["Para produzir mais lactose", "Para limitar multiplicação microbiana", "Para aumentar açúcar", "Para eliminar proteínas"], correta:1, explicacao:"Manter a refrigeração durante armazenamento e transporte ajuda a limitar a multiplicação de microrganismos."},
    {estacao:4, nivel:"dificil", pergunta:"Qual troca tende a reduzir MAIS a gordura sem retirar todo o cálcio?", opcoes:["Leite desnatado por creme de leite", "Leite integral por leite desnatado", "Iogurte natural por manteiga", "Leite desnatado por manteiga"], correta:1, explicacao:"Trocar leite integral por desnatado reduz a quantidade de gordura e ainda fornece cálcio."},
    {estacao:4, nivel:"dificil", pergunta:"Qual laticínio apresenta MAIOR densidade energética por 100 g?", opcoes:["Leite desnatado", "Iogurte natural", "Manteiga", "Leite integral"], correta:2, explicacao:"A manteiga concentra gordura, que torna o produto mais calórico por 100 g."},
    {estacao:4, nivel:"dificil", pergunta:"Qual medida atende melhor quem tem alergia confirmada à proteína do leite?", opcoes:["Evitar produtos com o alérgeno e contato cruzado", "Escolher apenas sem lactose", "Ignorar avisos do rótulo", "Ferver qualquer queijo"], correta:0, explicacao:"Evitar o alérgeno e o contato cruzado reduz a exposição às proteínas do leite que causam a reação."},
    {estacao:4, nivel:"dificil", pergunta:"Por que leite sem lactose pode continuar inadequado para alergia ao leite?", opcoes:["Contém apenas água", "Pode conter proteínas do leite", "Não possui minerais", "Tem sempre cafeína"], correta:1, explicacao:"Leite sem lactose ainda pode conter proteínas do leite, que são as responsáveis pela reação alérgica."},
    {estacao:4, nivel:"dificil", pergunta:"Um preparo leva 2 porções de iogurte de 100 kcal e queijo 85. Total?", opcoes:["275 kcal", "265 kcal", "285 kcal", "300 kcal"], correta:2, explicacao:"As duas porções de iogurte somam 200 kcal. Com mais 85 kcal do queijo, o total chega a 285 kcal."},
    {estacao:5, nivel:"facil", pergunta:"Qual bebida, em 100 ml, normalmente não fornece calorias?", opcoes:["Refrigerante comum", "Suco de uva integral", "Leite integral", "Água mineral"], correta:3, explicacao:"A água mineral pura não tem açúcares, proteínas nem gorduras, então não fornece calorias."},
    {estacao:5, nivel:"facil", pergunta:"Qual bebida geralmente tem MAIS açúcar livre por 100 ml?", opcoes:["Água mineral", "Chá sem açúcar", "Refrigerante comum", "Café preto sem açúcar"], correta:2, explicacao:"O refrigerante comum costuma conter açúcar adicionado. As demais opções listadas são sem açúcar."},
    {estacao:5, nivel:"facil", pergunta:"Qual bebida costuma ter MENOS de 10 kcal em 100 ml?", opcoes:["Refrigerante comum", "Água mineral", "Suco de uva integral", "Leite integral"], correta:1, explicacao:"A água mineral pura não fornece calorias e fica abaixo de 10 kcal por 100 ml."},
    {estacao:5, nivel:"facil", pergunta:"Por que a quantidade da porção importa no rótulo de uma bebida?", opcoes:["Porque altera o total consumido", "Porque muda a cor", "Porque muda a marca", "Porque elimina calorias"], correta:0, explicacao:"O rótulo informa valores para uma quantidade de referência. Beber uma porção maior muda o total consumido."},
    {estacao:5, nivel:"facil", pergunta:"Qual bebida, quando pura, costuma ter zero kcal?", opcoes:["Suco adoçado", "Água", "Refrigerante comum", "Vitamina com açúcar"], correta:1, explicacao:"A água pura hidrata sem acrescentar calorias."},
    {estacao:5, nivel:"medio", pergunta:"Qual escolha tende a apresentar MENOS carboidratos por 100 ml?", opcoes:["Suco de laranja integral", "Refrigerante comum", "Água mineral", "Leite integral"], correta:2, explicacao:"A água mineral pura não contém carboidratos, ao contrário das outras bebidas listadas."},
    {estacao:5, nivel:"medio", pergunta:"Qual bebida geralmente oferece MAIS proteína por 100 ml?", opcoes:["Água mineral", "Refrigerante comum", "Chá sem açúcar", "Leite integral"], correta:3, explicacao:"O leite integral contém proteínas do leite. As outras bebidas da lista contêm pouca ou nenhuma proteína."},
    {estacao:5, nivel:"medio", pergunta:"O que significa açúcar adicionado em uma bebida?", opcoes:["Açúcar colocado durante processamento ou preparo", "Todo mineral natural", "Fibra presente na fruta", "Toda água da receita"], correta:0, explicacao:"Açúcar adicionado é aquele incorporado durante o preparo ou a fabricação da bebida."},
    {estacao:5, nivel:"medio", pergunta:"Uma bebida tem 80 kcal por 200 ml. Em 400 ml, são:", opcoes:["120 kcal", "160 kcal", "180 kcal", "200 kcal"], correta:1, explicacao:"400 ml equivalem a duas porções de 200 ml. Multiplique 80 por 2 para obter 160 kcal."},
    {estacao:5, nivel:"medio", pergunta:"Qual atitude é mais adequada para reduzir refrigerante na rotina?", opcoes:["Dobrar a porção", "Adicionar xarope ao refrigerante", "Substituir parte do consumo por água", "Trocar por bebida mais doce"], correta:2, explicacao:"Trocar parte do refrigerante por água reduz a quantidade de refrigerante consumida na rotina."},
    {estacao:5, nivel:"dificil", pergunta:"Qual substituição reduz MAIS o açúcar adicionado de uma bebida?", opcoes:["Água por refrigerante comum", "Chá sem açúcar por chá adoçado", "Refrigerante comum por água", "Café sem açúcar por café adoçado"], correta:2, explicacao:"Ao substituir o refrigerante comum por água, você deixa de consumir o açúcar adicionado daquela porção."},
    {estacao:5, nivel:"dificil", pergunta:"Qual bebida tende a apresentar MAIOR densidade energética por 100 ml?", opcoes:["Água mineral", "Chá sem açúcar", "Café preto sem açúcar", "Leite integral"], correta:3, explicacao:"O leite integral tem gordura, proteínas e lactose, que fornecem mais energia que as demais opções."},
    {estacao:5, nivel:"dificil", pergunta:"Uma pessoa troca duas porções de suco de 110 kcal por água. Economiza:", opcoes:["110 kcal", "220 kcal", "200 kcal", "240 kcal"], correta:1, explicacao:"Cada porção fornece 110 kcal. Ao trocar as duas por água, a diferença é de 220 kcal."},
    {estacao:5, nivel:"dificil", pergunta:"Se um produto tem 8 g de açúcar por 100 ml, em 350 ml há:", opcoes:["30 g", "24 g", "28 g", "32 g"], correta:2, explicacao:"350 ml equivalem a 3,5 porções de 100 ml. Multiplique 8 g por 3,5 para obter 28 g."},
    {estacao:5, nivel:"dificil", pergunta:"Ao comparar hidratação e consumo de energia, qual frase esta correta?", opcoes:["Refrigerante não contém açúcar", "Toda bebida tem as mesmas calorias", "Suco coado sempre tem mais fibra", "Água hidrata sem fornecer calorias"], correta:3, explicacao:"A água repõe líquidos sem fornecer energia, pois não contém nutrientes calóricos."},

    // Questões da aba Questões médias e difíceis. Os comentários mantêm os IDs da planilha.
    // N1_M01
    {estacao:3, nivel:"medio", pergunta:"Em um prato com arroz e frango, o que cada um fornece principalmente?", opcoes:["Arroz é fonte de proteína; frango, de amido", "Arroz fornece principalmente carboidratos; frango, proteínas", "Ambos fornecem apenas vitaminas", "Ambos são fontes exclusivas de gordura"], correta:1, explicacao:"O arroz fornece principalmente carboidratos, enquanto o frango se destaca pelas proteínas."},
    // N1_M02
    {estacao:2, nivel:"medio", pergunta:"Além de proteínas vegetais, o que o feijão também fornece?", opcoes:["Nenhum outro nutriente", "Apenas gordura", "Carboidratos, fibras e minerais", "Apenas água"], correta:2, explicacao:"O feijão reúne proteínas vegetais, carboidratos, fibras e minerais."},
    // N1_M03
    {estacao:3, nivel:"medio", pergunta:"Qual ingrediente acrescenta mais gordura ao preparar um frango grelhado?", opcoes:["Azeite", "Água", "Sal", "Arroz cozido"], correta:0, explicacao:"O azeite é composto principalmente por gorduras e acrescenta lipídios ao preparo."},
    // N1_D04
    {estacao:2, nivel:"dificil", pergunta:"Ao trocar o frango por lentilha cozida em um prato, o que é correto?", opcoes:["A refeição perde toda proteína", "A lentilha fornece exclusivamente lipídios", "A lentilha fornece proteínas vegetais, carboidratos e fibras", "A lentilha é equivalente ao frango em todos os nutrientes"], correta:2, explicacao:"A lentilha fornece proteínas vegetais, carboidratos e fibras. Sua composição é diferente da do frango."},
    // N1_D05
    {estacao:3, nivel:"dificil", pergunta:"Por que uma fonte de proteína pode conter outros nutrientes?", opcoes:["Porque um alimento pode reunir vários nutrientes", "Porque proteína é o mesmo que vitamina", "Porque todos os alimentos têm a mesma composição", "Porque só suplementos têm proteínas"], correta:0, explicacao:"O ovo, por exemplo, contém proteínas, gorduras, vitaminas e minerais."},
    // N1_D06
    {estacao:3, nivel:"dificil", pergunta:"Ao colocar mais azeite no preparo do frango, o que tende a acontecer?", opcoes:["Diminuem obrigatoriamente as calorias", "Aumenta o teor de gorduras e a energia da receita", "O alimento passa a ter somente proteínas", "O arroz perde todos os carboidratos"], correta:1, explicacao:"O azeite acrescenta gordura e energia ao prato. A diferença depende da quantidade adicionada."},
    // N1_M07
    {estacao:0, nivel:"medio", pergunta:"Qual destes ingredientes de uma salada de frutas fornece vitamina C?", opcoes:["Laranja", "Azeite", "Sal", "Água pura"], correta:0, explicacao:"A laranja fornece vitamina C, que também ajuda o corpo a absorver ferro de alimentos como o feijão."},
    // N1_M08
    {estacao:4, nivel:"medio", pergunta:"Qual ingrediente acrescenta cálcio e proteínas a uma salada de frutas?", opcoes:["Açúcar", "Iogurte natural", "Água", "Gelo"], correta:1, explicacao:"O iogurte natural acrescenta cálcio e proteínas à salada de frutas."},
    // N1_M09
    {estacao:0, nivel:"medio", pergunta:"Que componente do mamão o corpo pode transformar em vitamina A?", opcoes:["Amido", "Colesterol", "Betacaroteno", "Lactose"], correta:2, explicacao:"O betacaroteno é um pigmento vegetal que o corpo pode converter em vitamina A."},
    // N1_D10
    {estacao:0, nivel:"dificil", pergunta:"Por que misturar frutas diferentes ajuda a variar a alimentação?", opcoes:["Todas têm a mesma composição", "A variedade amplia a oferta de nutrientes", "Elimina a necessidade de outras refeições", "Frutas não contêm carboidratos"], correta:1, explicacao:"As frutas variam em fibras, vitaminas, minerais e outros compostos. Combiná-las diversifica a alimentação."},
    // N1_D11
    {estacao:4, nivel:"dificil", pergunta:"Como adaptar uma receita com iogurte para alguém com alergia à proteína do leite?", opcoes:["Usar iogurte comum mesmo assim", "Retirar todas as frutas", "Escolher um substituto seguro e verificar seus nutrientes", "Usar qualquer produto sem lactose"], correta:2, explicacao:"Produtos sem lactose ainda podem conter proteínas do leite. A alternativa deve ser segura para a alergia."},
    // N1_D12
    {estacao:0, nivel:"dificil", pergunta:"Qual combinação usa vitamina C para ajudar na absorção de ferro vegetal?", opcoes:["Laranja acompanhando uma refeição com feijão", "Azeite com água", "Sal com açúcar", "Banana com gelo"], correta:0, explicacao:"A vitamina C da laranja pode ajudar o corpo a absorver o ferro presente no feijão."},
    // N1_M13
    {estacao:2, nivel:"medio", pergunta:"Em uma tapioca com ovos, qual ingrediente fornece principalmente carboidratos?", opcoes:["Ovo", "Goma de tapioca", "Azeite", "Sal"], correta:1, explicacao:"A goma de tapioca é rica em amido, um carboidrato que fornece energia."},
    // N1_M14
    {estacao:4, nivel:"medio", pergunta:"Ao comparar rótulos de laticínios, quanta energia fornece 1 g de gordura?", opcoes:["0 kcal", "2 kcal", "4 kcal", "9 kcal"], correta:3, explicacao:"Para estimar a energia dos alimentos, usa-se cerca de 9 kcal por grama de gordura."},
    // N1_M15
    {estacao:3, nivel:"medio", pergunta:"O que aumenta a energia total de uma tapioca com ovos?", opcoes:["Adicionar mais azeite", "Adicionar apenas água", "Deixar esfriar após o preparo", "Servir em um prato maior"], correta:0, explicacao:"Adicionar azeite acrescenta gordura e aumenta a energia total do preparo."},
    // N1_D16
    {estacao:2, nivel:"dificil", pergunta:"Uma refeição tem 30 g de carboidratos, 15 g de proteínas e 10 g de gorduras. Qual a energia estimada?", opcoes:["210 kcal", "270 kcal", "300 kcal", "390 kcal"], correta:1, explicacao:"Use 4 kcal/g para carboidratos e proteínas e 9 kcal/g para gorduras: 30 x 4 + 15 x 4 + 10 x 9 = 270 kcal."},
    // N1_D17
    {estacao:2, nivel:"dificil", pergunta:"Por que duas tapiocas com o mesmo tipo de recheio podem ter calorias diferentes?", opcoes:["Porque a cor do prato muda energia", "Porque toda receita tem calorias fixas", "Porque quantidades de goma, ovos e gordura podem variar", "Porque aquecer elimina todas as calorias"], correta:2, explicacao:"A energia total depende das quantidades de goma, ovos e gordura usadas em cada preparo."},
    // N1_D18
    {estacao:1, nivel:"dificil", pergunta:"O que tende a acrescentar fibras a uma refeição com ovos?", opcoes:["Adicionar fruta inteira ou hortaliça à refeição", "Adicionar apenas mais óleo", "Remover toda a água", "Acrescentar apenas sal"], correta:0, explicacao:"Frutas inteiras e hortaliças acrescentam fibras sem exigir que os ovos sejam retirados."},
    // N1_M19
    {estacao:2, nivel:"medio", pergunta:"Entre arroz, feijão, peixe e cenoura, qual alimento é uma leguminosa?", opcoes:["Arroz", "Feijão", "Peixe", "Cenoura"], correta:1, explicacao:"O feijão é uma leguminosa e fornece fibras, proteínas vegetais e outros nutrientes."},
    // N1_M20
    {estacao:1, nivel:"medio", pergunta:"Qual dos ingredientes abaixo é fonte de betacaroteno?", opcoes:["Sal", "Água", "Cenoura", "Azeite"], correta:2, explicacao:"A cenoura tem betacaroteno, um pigmento que o corpo pode usar para produzir vitamina A."},
    // N1_M21
    {estacao:1, nivel:"medio", pergunta:"Por que combinar brócolis e cenoura em um prato?", opcoes:["Para ampliar a variedade de nutrientes e fibras", "Para eliminar todos os carboidratos", "Porque são fontes exclusivas de proteína", "Porque substituem obrigatoriamente o peixe"], correta:0, explicacao:"Hortaliças variadas acrescentam fibras, vitaminas e minerais à refeição."},
    // N1_D22
    {estacao:3, nivel:"dificil", pergunta:"Todo peixe fornece a mesma quantidade de ômega-3?", opcoes:["Sim, qualquer peixe tem composição idêntica", "Não, o conteúdo de gordura e ômega-3 varia entre espécies", "Sim, desde que seja grelhado", "Não, peixes não contêm lipídios"], correta:1, explicacao:"A quantidade de gordura e de ômega-3 varia com a espécie do peixe e com outros fatores."},
    // N1_D23
    {estacao:2, nivel:"dificil", pergunta:"O que melhor descreve a combinação de arroz com feijão?", opcoes:["Não tem nutrientes relevantes", "Sempre supre todas as necessidades", "Fornece nutrientes e pode integrar uma refeição variada", "Só pode ser consumida com carne vermelha"], correta:2, explicacao:"Arroz e feijão fornecem nutrientes complementares e podem fazer parte de uma refeição variada."},
    // N1_D24
    {estacao:1, nivel:"dificil", pergunta:"O que tende a mudar se você retirar todas as hortaliças de um prato?", opcoes:["Menos variedade de fibras, vitaminas e minerais", "Aumento garantido de vitaminas", "Desaparecimento dos carboidratos", "O peixe passa a contar como leguminosa"], correta:0, explicacao:"O prato tende a perder parte das fibras, vitaminas e minerais que as hortaliças forneciam."},
    // N1_M25
    {estacao:5, nivel:"medio", pergunta:"Se faltam duas horas para um treino, qual opção pode compor um lanche pré-treino?", opcoes:["Banana com iogurte natural, em porção tolerada", "Frituras em grande quantidade", "Somente óleo", "Refeição muito volumosa e gordurosa"], correta:0, explicacao:"Banana e iogurte oferecem carboidratos e proteínas. A porção depende da tolerância individual."},
    // N1_M26
    {estacao:0, nivel:"medio", pergunta:"Por que incluir banana em uma vitamina antes do treino?", opcoes:["Substitui a hidratação", "Fornece carboidratos que contribuem com energia", "Não contém carboidratos", "Impede qualquer desconforto"], correta:1, explicacao:"A banana fornece carboidratos que contribuem com energia antes da atividade."},
    // N1_M27
    {estacao:5, nivel:"medio", pergunta:"Muita aveia na vitamina causa desconforto antes do treino. Qual ajuste faz sentido?", opcoes:["Aumentar a aveia obrigatoriamente", "Acrescentar mais óleo", "Reduzir a porção de aveia e verificar a tolerância", "Cancelar o treino em todos os casos"], correta:2, explicacao:"Muita fibra perto do exercício pode causar desconforto. Ajuste a quantidade conforme a tolerância."},
    // N1_D28
    {estacao:5, nivel:"dificil", pergunta:"Faltam 20 minutos para o treino e a pessoa sente necessidade de comer. Qual opção faz mais sentido?", opcoes:["Aumentar bastante a gordura", "Acrescentar muito farelo", "Manter uma refeição volumosa", "Escolher uma porção pequena de alimento já tolerado"], correta:3, explicacao:"Com pouco tempo, uma porção pequena de um alimento já tolerado pode ajudar a evitar desconforto."},
    // N1_D29
    {estacao:5, nivel:"dificil", pergunta:"Uma vitamina tem 45 g de carboidratos, 12 g de proteínas e 5 g de gorduras. Qual a energia estimada?", opcoes:["225 kcal", "273 kcal", "313 kcal", "365 kcal"], correta:1, explicacao:"Pelos fatores de 4, 4 e 9 kcal por grama, a conta é 45 x 4 + 12 x 4 + 5 x 9 = 273 kcal."},
    // N1_D30
    {estacao:4, nivel:"dificil", pergunta:"O iogurte comum causa desconforto antes do treino. Qual conclusão faz mais sentido?", opcoes:["Todo mundo deve evitar laticínios antes do treino", "A banana deve sempre ser excluída", "Adaptar a receita à tolerância e às restrições da pessoa", "A receita deve ser igual para todos"], correta:2, explicacao:"O iogurte pode ser trocado por uma alternativa adequada à tolerância e às restrições da pessoa."}
];

buscar_alimento = function(_nome) {
    for (var i=0; i<array_length(banco_ingredientes); i++) {
        if (banco_ingredientes[i].nome == _nome) return banco_ingredientes[i];
    }
    return undefined;
};
tem_ingrediente = function(_nome) {
    for (var i=0; i<array_length(sacola); i++) if (sacola[i] == _nome) return true;
    return false;
};
coletar_ingrediente = function(_nome) {
    if (tem_ingrediente(_nome)) return false;
    array_push(sacola, _nome);
    pia_concluida = false;
    fogao_concluido = false;
    ingredientes_coletados = array_length(sacola);
    return true;
};

sortear_pergunta = function(_nivel, _setor) {
    // Filtra pela estacao E pelo nivel de dificuldade da missao.
    var disponiveis = [];
    for (var i = 0; i < array_length(banco_perguntas); i++) {
        if (banco_perguntas[i].nivel != _nivel || banco_perguntas[i].estacao != _setor) continue;
        var usada = false;
        for (var j = 0; j < array_length(perguntas_usadas); j++) {
            if (perguntas_usadas[j] == i) { usada = true; break; }
        }
        if (!usada) array_push(disponiveis, i);
    }
    // Ao esgotar uma combinacao, limpa somente seu historico.
    if (array_length(disponiveis) == 0) {
        var restantes = [];
        for (var k = 0; k < array_length(perguntas_usadas); k++) {
            var usada_idx = perguntas_usadas[k];
            if (banco_perguntas[usada_idx].nivel != _nivel || banco_perguntas[usada_idx].estacao != _setor) {
                array_push(restantes, usada_idx);
            }
        }
        perguntas_usadas = restantes;
        for (var idx_pergunta = 0; idx_pergunta < array_length(banco_perguntas); idx_pergunta++) {
            if (banco_perguntas[idx_pergunta].nivel == _nivel && banco_perguntas[idx_pergunta].estacao == _setor) {
                array_push(disponiveis, idx_pergunta);
            }
        }
    }
    if (array_length(disponiveis) == 0) return undefined;
    // Evita repetir a ultima pergunta quando um novo ciclo comeca.
    var _chave = string(_setor) + ":" + _nivel;
    var _ultimo = -1;
    var _pos = -1;
    for (var u = 0; u < array_length(perguntas_ultimas); u++) {
        if (perguntas_ultimas[u].chave == _chave) {
            _pos = u;
            _ultimo = perguntas_ultimas[u].indice;
            break;
        }
    }
    if (array_length(disponiveis) > 1) {
        for (var v = 0; v < array_length(disponiveis); v++) {
            if (disponiveis[v] == _ultimo) {
                array_delete(disponiveis, v, 1);
                break;
            }
        }
    }
    var escolhido = disponiveis[irandom(array_length(disponiveis) - 1)];
    var _registro = {chave: _chave, indice: escolhido};
    if (_pos < 0) array_push(perguntas_ultimas, _registro);
    else perguntas_ultimas[_pos] = _registro;
    array_push(perguntas_usadas, escolhido);
    salvar_economia(); // preserva o historico mesmo ao fechar o jogo
    return banco_perguntas[escolhido];
};

// Indica se a sacola ja tem pelo menos um ingrediente da estacao (setor) informada.
estacao_na_sacola = function(_setor) {
    for (var i_est = 0; i_est < array_length(sacola); i_est++) {
        var al_est = buscar_alimento(sacola[i_est]);
        if (!is_undefined(al_est) && al_est.setor == _setor) return true;
    }
    return false;
};

// Avalia quantidades, energia e grupos de todos os ingredientes escolhidos.
avaliar_prato = function() {
    var m=missoes[indice_missao];
    var total_coletado = array_length(sacola);
    var minimo_exigido = m.nivel == "final" ? m.quantidade_min : m.quantidade;
    if (total_coletado < minimo_exigido || total_coletado > m.quantidade) {
        var texto_quantidade = m.nivel == "final" ? "Use de 7 a 8 ingredientes." : "Quantidade exigida: " + string(m.quantidade);
        return {aprovado:false, texto:texto_quantidade};
    }
    if (!m.livre) {
        for (var i=0;i<array_length(m.ingredientes);i++) {
            if (!tem_ingrediente(m.ingredientes[i])) return {aprovado:false,texto:"Falta ingrediente da receita."};
        }
        return {aprovado:true,texto:"Receita guiada completa!"};
    }
    var soma=0;
    var grupos=[];
    var qtd_vegetais=0;
    for (var s=0;s<array_length(sacola);s++) {
        var alimento=buscar_alimento(sacola[s]);
        if (is_undefined(alimento)) return {aprovado:false,texto:"Ingrediente nao cadastrado."};
        soma+=alimento.kcal;
        for (var v=0;v<array_length(alimento.grupos);v++) if(alimento.grupos[v]=="vegetal") qtd_vegetais++;
        for (var g=0;g<array_length(alimento.grupos);g++) {
            var grupo=alimento.grupos[g];
            var existe=false;
            for(var a=0;a<array_length(grupos);a++) if(grupos[a]==grupo) existe=true;
            if (!existe) array_push(grupos,grupo);
        }
    }
    if (m.nivel == "final" && qtd_vegetais < 2) return {aprovado:false,texto:"O Chef pediu pelo menos dois vegetais."};
    if (m.nivel == "final") {
        for (var est = 0; est < array_length(nomes); est++) {
            if (!estacao_na_sacola(est)) return {aprovado:false,texto:"Desafio final: use as 6 estacoes. Falta: " + nomes[est] + "."};
        }
    }
    if (soma<m.kcal_min || soma>m.kcal_max) {
        return {aprovado:false,texto:"Energia " + string(soma) + " kcal. Meta: " + string(m.kcal_min) + "-" + string(m.kcal_max) + " kcal."};
    }
    for (var r=0;r<array_length(m.requisitos);r++) {
        var achou=false;
        for (var b=0;b<array_length(grupos);b++) if(grupos[b]==m.requisitos[r]) achou=true;
        if (!achou) return {aprovado:false,texto:"Falta grupo: " + m.requisitos[r] + " ("+string(soma)+" kcal)."};
    }
    return {aprovado:true,texto:"Prato aprovado! Energia: " + string(soma) + " kcal."};
};

// Os minigames de preparo usam os alimentos coletados na receita atual.
estacao_preparo = "";

ingredientes_do_preparo = function(_estacao) {
    var tipo = missoes[indice_missao].preparo;
    var lista = [];
    if (tipo != _estacao && tipo != "ambos") return lista;

    // A ordem do fogão é uma regra do minigame: grãos, proteínas e hortaliças.
    var setores = _estacao == "pia" ? [1] : [2, 3, 1];
    for (var i = 0; i < array_length(setores); i++) {
        for (var j = 0; j < array_length(sacola); j++) {
            var alimento = buscar_alimento(sacola[j]);
            if (alimento.setor == setores[i] && (_estacao == "pia" || alimento.nome != "Pepino")) {
                array_push(lista, alimento.nome);
            }
        }
    }
    return lista;
};

proxima_etapa_preparo = function() {
    if (!pia_concluida && array_length(ingredientes_do_preparo("pia")) > 0) return "pia";
    if (!fogao_concluido && array_length(ingredientes_do_preparo("fogao")) > 0) return "fogao";
    return "";
};

aviso_proximo_preparo = function(_etapa) {
    if (_etapa == "pia") return "Siga para a pia e lave os ingredientes.";
    if (_etapa == "fogao") return "Siga para o fogao e prepare a receita.";
    return "Preparo completo! Siga para a bancada.";
};

abrir_preparo = function(_estacao) {
    var titulo = _estacao == "pia" ? "Pia: " : "Fogao: ";
    if (!missao_ativa) {
        mensagem = titulo + "Fale com o Chef primeiro.";
        return;
    }
    var avaliacao = avaliar_prato();
    if (!avaliacao.aprovado) {
        mensagem = titulo + avaliacao.texto;
        return;
    }
    var proxima = proxima_etapa_preparo();
    if (proxima != _estacao) {
        mensagem = titulo + aviso_proximo_preparo(proxima);
        return;
    }

    estacao_preparo = _estacao;
    preparo_ativo = true;
    preparo_ingredientes = ingredientes_do_preparo(_estacao);
    preparo_item = 0;
    mensagem_preparo = "";
    if (_estacao == "pia") {
        reiniciar_lavagem();
    } else {
        fogao_opcoes = [];
        for (var i = array_length(preparo_ingredientes) - 1; i >= 0; i--) {
            array_push(fogao_opcoes, preparo_ingredientes[i]);
        }
        fogao_escolha = 0;
        fogao_tempo = 0.8;
    }
};

reiniciar_lavagem = function() {
    pia_x = 500;
    pia_y = 431;
    pia_virada = false;
    pia_limpeza = [0, 0, 0];
};

finalizar_preparo_estacao = function() {
    if (estacao_preparo == "pia") pia_concluida = true;
    else fogao_concluido = true;
    estacao_preparo = "";
    preparo_ativo = false;
    tocar_som(snd_ding, 0.65);
    mensagem = aviso_proximo_preparo(proxima_etapa_preparo());
};

// Seleciona ingrediente na estacao; a resposta pode ser obrigatoria ou nao.
iniciar_escolha_ingrediente = function(_indice, _setor) {
    indice_ingrediente_pendente = _indice;
    setor_atual = _setor;
    var m=missoes[indice_missao];
    {
        // Desafio final: so perguntas do nivel dificil. Um erro reprova o jogador.
        var q=sortear_pergunta(m.nivel=="final" ? "dificil" : m.nivel, _setor);
        if (is_undefined(q)) { mensagem="Nenhuma pergunta cadastrada nesta estacao e nivel."; return; }
        pergunta=q.pergunta;
        opcoes=q.opcoes;
        correta=q.correta;
        explicacao_resposta = q.explicacao;
        pergunta_ativa=true;
        pergunta_bloqueio=2;
    }
};

// Lista ingredientes elegiveis de uma estacao nas fases livres.
abrir_estacao = function(_setor) {
    var m=missoes[indice_missao];
    if (array_length(sacola)>=m.quantidade) {
        mensagem="Sacola cheia! Va a bancada ou remova um ingrediente com R.";
        return;
    }
    if (!m.livre) {
        for(var i=0;i<array_length(m.ingredientes);i++) {
            var f=buscar_alimento(m.ingredientes[i]);
            if (!is_undefined(f) && f.setor==_setor && !tem_ingrediente(f.nome)) {
                iniciar_escolha_ingrediente(i,_setor); return;
            }
        }
        mensagem="Nenhum ingrediente pendente nesta estacao.";
        return;
    }
    if (m.nivel=="final" && estacao_na_sacola(_setor)) {
        var faltam_est = 0;
        for (var e_f = 0; e_f < array_length(nomes); e_f++) if (!estacao_na_sacola(e_f)) faltam_est++;
        if (m.quantidade - array_length(sacola) <= faltam_est) {
            mensagem="Reserve espaco: ainda faltam " + string(faltam_est) + " estacao(oes) no prato. Use R para remover um item.";
            return;
        }
    }
    selecao_opcoes=[];
    selecao_setor=_setor;
    for(var j=0;j<array_length(banco_ingredientes);j++) {
        var a=banco_ingredientes[j];
        if(a.setor==_setor && !tem_ingrediente(a.nome)) array_push(selecao_opcoes,j);
    }
    if (array_length(selecao_opcoes)==0) {mensagem="Todos os ingredientes desta estacao ja foram usados.";return;}
    selecao_ativa=true;
};
preparo_ativo = false;
etapa_preparo = 0;
mensagem_preparo = "";
// Escala de dificuldade: facil, medio, dificil e desafio final.
// Valores centralizados para facilitar a calibracao com os testes de usuarios.
nivel_minigame = function() {
    switch (missoes[indice_missao].nivel) {
        case "facil": return 0;
        case "medio": return 1;
        case "dificil": return 2;
        default: return 3;
    }
};
metas_frutas = [10, 13, 16, 20];
velocidades_corte = [2, 3, 4, 5];
velocidades_graos = [0.5, 0.7, 0.9, 1.0];
zonas_graos_inicio = [80, 82, 84, 85];
zonas_graos_fim = [90, 90, 90, 90];
tempos_proteina_seg = [5, 6, 7, 8];
zonas_proteina_inicio = [80, 81, 82, 82];
zonas_proteina_fim = [90, 89, 88, 87];
velocidades_laticinios = [0.65, 0.85, 1.0, 1.1];
zonas_laticinios_inicio = [75, 76, 77, 78];
zonas_laticinios_fim = [85, 83, 82, 82];
metas_bebidas = [8, 10, 12, 14];
periodos_bebidas = [1.40, 1.20, 1.05, 0.90];
janelas_bebidas = [36, 30, 26, 22];
metas_montagem = [4, 5, 6, 7];

// CORTE
corte_ativo = false;
corte_posicao = 0;
corte_velocidade = 2;
corte_direcao = 1;
corte_acertos = 0;
corte_erros = 0;
corte_zona_inicio = 40;
corte_zona_fim = 60;
brocolis_preparado = false;
// GRAOS
arroz_ativo = false;
arroz_preparado = false;
arroz_progresso = 0;
arroz_velocidade = 0.5;
arroz_zona_inicio = 80;
arroz_zona_fim = 90;
arroz_tentativas = 0;
// PROTEINAS
frango_ativo = false;
frango_preparado = false;
frango_temperatura = 40;
frango_zona_inicio = 80;
frango_zona_fim = 90;
frango_aquecimento = 0.35;
frango_ajuste = 1.2;
frango_tempo_ideal = 0;
frango_tempo_necessario = 300;
frango_dificuldade = 1;
frango_oscilacao = 0;
// MONTAGEM
montagem_ativa = false;
montagem_concluida = false;
montagem_sequencia = [];
montagem_posicao = 0;
montagem_erros = 0;
montagem_fase = 0;
montagem_tempo_memoria = 3 * room_speed;
montagem_tempo_jogo = 12 * room_speed;
montagem_cronometro = 0;
montagem_tamanho = 4;
mensagem_conclusao = "";
tempo_mensagem_conclusao = 0;
xp_inicio_missao = 0;
xp_ganho_missao = 0;
receita_concluida_nome = "";
classificacao_missao = "";
banco_montagem = [
    [2,2,1,1], [1,2,1,2], [3,4,3,4], [1,1,4,2], [4,2,3,1],
    [2,3,1,4], [3,3,4,1], [4,1,2,3], [2,4,4,1], [1,3,2,4]
];

// Limite de erros por tentativa. Ao esgotar, reinicia o minigame atual,
// sem apagar ingredientes coletados anteriormente. O relogio global continua.
limite_erros_minigame = function() {
    return max(1, 3 - nivel_minigame());
};
mini_erros = 0;
mini_reinicios = 0;
frango_fora_frames = 0;
frango_iniciou_aquecimento = false;
mini_registrar_erro = function(_mensagem) {
    mini_erros++;
    if (mini_erros < limite_erros_minigame()) {
        mensagem_preparo = _mensagem + " (" + string(mini_erros) + "/" + string(limite_erros_minigame()) + ")";
        if (!corte_ativo) tocar_som(snd_erro, 0.7); // no corte, o som da faca ja avisa o erro
        return false;
    }
    mini_erros = 0;
    mini_reinicios++;
    tocar_som(snd_reinicio, 0.8);
    // Preserva o tipo de minigame atual, reiniciando so sua contagem.
    if (corte_ativo) {
        corte_acertos = 0; corte_erros = 0; corte_posicao = 0;
        corte_velocidade = velocidades_corte[nivel_minigame()];
    }
    if (arroz_ativo) {
        arroz_progresso = 0; arroz_tentativas = 0;
    }
    if (frango_ativo) {
        frango_temperatura = 40; frango_tempo_ideal = 0;
        frango_fora_frames = 0; frango_iniciou_aquecimento = false;
    }
    if (fruta_ativo) {
        fruta_acertos = 0; fruta_bonus_xp = 0;
        fruta_tempo = 20 * room_speed; fruta_alvo = irandom_range(0,9);
        fruta_aguardando_soltar = true;
    }
    if (leite_ativo) leite_nivel = 0;
    if (bebida_ativo) { bebida_progresso = 0; bebida_nova_batida(); }
    if (montagem_ativa) {
        montagem_posicao = 0; montagem_erros = 0; montagem_fase = 0;
        montagem_cronometro = montagem_tempo_memoria;
        som_montagem_idx = -1;
    }
    mensagem_preparo = "LIMITE DE ERROS! Contagem reiniciada. " + _mensagem;
    return true;
};

// ==========================================
// INTEGRACAO DOS MINIGAMES NAS ESTACOES
// ==========================================
minigame_ativo = false;
ingrediente_pendente = -1; // posicao do ingrediente na missao
setor_pendente = -1;
fruta_ativo = false;
fruta_alvo = 0;
fruta_tempo = 0;
fruta_aguardando_soltar = false;
fruta_acertos = 0;
fruta_meta = 10;
fruta_bonus_xp = 0;
leite_ativo = false;
leite_nivel = 0;
leite_velocidade = 0.65;
bebida_ativo = false;
bebida_progresso = 0;
bebida_meta = 8;
bebida_alvo = 1;
bebida_fase = 0;
bebida_periodo = 1.4;
bebida_janela = 36;
bebida_zona_ini = 40;
bebida_zona_fim = 76;
bebida_nova_batida = function() {
    bebida_fase = 0;
    bebida_alvo = irandom_range(1, 2);
    bebida_zona_ini = irandom_range(32, 64 - bebida_janela div 2);
    bebida_zona_fim = bebida_zona_ini + bebida_janela;
};
leite_zona_inicio = 75;
leite_zona_fim = 85;

// Inicia o desafio da estacao APOS acertar a pergunta.
iniciar_minigame_setor = function(_setor, _posicao) {
    setor_pendente = _setor;
    ingrediente_pendente = _posicao;
    var nivel_atual = nivel_minigame();
    fruta_meta = metas_frutas[nivel_atual];
    corte_velocidade = velocidades_corte[nivel_atual];
    arroz_velocidade = velocidades_graos[nivel_atual];
    arroz_zona_inicio = zonas_graos_inicio[nivel_atual];
    arroz_zona_fim = zonas_graos_fim[nivel_atual];
    frango_tempo_necessario = tempos_proteina_seg[nivel_atual] * room_speed;
    frango_zona_inicio = zonas_proteina_inicio[nivel_atual];
    frango_zona_fim = zonas_proteina_fim[nivel_atual];
    leite_velocidade = velocidades_laticinios[nivel_atual];
    leite_zona_inicio = zonas_laticinios_inicio[nivel_atual];
    leite_zona_fim = zonas_laticinios_fim[nivel_atual];
    bebida_meta = metas_bebidas[nivel_atual];
    bebida_periodo = periodos_bebidas[nivel_atual];
    bebida_janela = janelas_bebidas[nivel_atual];
    mini_erros = 0; frango_fora_frames = 0; frango_iniciou_aquecimento = false;
    minigame_ativo = true;
    preparo_ativo = true; // bloqueia movimento durante o desafio
    corte_ativo = false;
    arroz_ativo = false;
    frango_ativo = false;
    fruta_ativo = false;
    leite_ativo = false;
    bebida_ativo = false;
    switch (_setor) {
        case 0: // Frutas: identificar a tecla indicada
            fruta_ativo = true;
            fruta_aguardando_soltar = true;
            fruta_alvo = irandom_range(0, 9);
            fruta_acertos = 0;
            fruta_bonus_xp = 0;
            fruta_tempo = 20 * room_speed;
            mensagem_preparo = "FRUTAS: acerte " + string(fruta_meta) + " numeros!";
            break;
        case 1: // Verduras: corte
            corte_ativo = true;
            corte_posicao = 0;
            corte_velocidade = velocidades_corte[nivel_atual];
            corte_direcao = 1;
            corte_acertos = 0;
            corte_erros = 0;
            mensagem_preparo = "CORTE: ESPACO na zona verde!";
            break;
        case 2: // Graos: cozimento
            arroz_ativo = true;
            arroz_progresso = 0;
            arroz_tentativas = 0;
            mensagem_preparo = "GRAOS: ESPACO no ponto ideal!";
            break;
        case 3: // Proteinas: temperatura
            frango_ativo = true;
            frango_temperatura = 40;
            frango_tempo_ideal = 0;
            frango_dificuldade = 1;
            mensagem_preparo = "PROTEINAS: controle com CIMA e BAIXO!";
            break;
        case 4: // Laticinios: dosagem
            leite_ativo = true;
            leite_nivel = 0;
            mensagem_preparo = "LATICINIOS: solte entre " + string(leite_zona_inicio) + " e " + string(leite_zona_fim) + "%!";
            break;
        case 5: // Bebidas: mistura
            bebida_ativo = true;
            bebida_progresso = 0;
            bebida_nova_batida();
            mensagem_preparo = "Acerte a tecla indicada quando o marcador estiver na zona verde!";
            break;
    }
};

// Conclui UM ingrediente (nao a missao inteira).
finalizar_ingrediente = function() {
    if (ingrediente_pendente < 0 || !missao_ativa) return;
    var m=missoes[indice_missao];
    var nome="";
    if(m.livre) nome=banco_ingredientes[ingrediente_pendente].nome;
    else nome=m.ingredientes[ingrediente_pendente];
    if(coletar_ingrediente(nome)) {
        tocar_som(snd_coleta, 0.9);
        var adicional=(setor_pendente==0)?fruta_bonus_xp:0;
        ganhar_xp(100+adicional);
        mensagem=nome+" coletado! +"+string(100+adicional)+" XP";
    }
    // A luz verde indica que a estacao participou da missao.
    concluidos[setor_pendente]=true;
    corte_ativo=false; arroz_ativo=false; frango_ativo=false;
    fruta_ativo=false; leite_ativo=false; bebida_ativo=false;
    fruta_bonus_xp=0; minigame_ativo=false; preparo_ativo=false;
    ingrediente_pendente=-1; setor_pendente=-1;
    // cargo atualizado dentro de ganhar_xp()
    if(ingredientes_coletados==m.quantidade || (m.nivel=="final" && ingredientes_coletados>=m.quantidade_min)) {
        mensagem_missao=(m.nivel=="final" && ingredientes_coletados<m.quantidade) ? "Ja pode finalizar com 7 ou coletar mais 1 ingrediente." : "Sacola completa! Confira o prato na bancada.";
        var proxima = proxima_etapa_preparo();
        if (proxima != "" && avaliar_prato().aprovado) mensagem_missao = aviso_proximo_preparo(proxima);
    }
};

// Inicia apenas a montagem na bancada.
iniciar_montagem = function() {
    preparo_ativo = true;
    montagem_ativa = true;
    montagem_concluida = false;
    montagem_fase = 0;
    montagem_posicao = 0;
    montagem_erros = 0; mini_erros = 0;
    som_montagem_idx = -1;
    montagem_cronometro = montagem_tempo_memoria;
    // Sequencia dinamica; a quantidade de setas cresce com o nivel.
    montagem_tamanho = metas_montagem[nivel_minigame()];
    montagem_sequencia = [];
    for (var pos_seta = 0; pos_seta < montagem_tamanho; pos_seta++) {
        array_push(montagem_sequencia, irandom_range(1, 4));
    }
    mensagem_preparo = "Memorize as setas para montar o prato!";
};

// =============================================
// CRONOMETRO GLOBAL DAS MISSOES (segundos)
// =============================================
// A missão média extra tem 4:00; o desafio final retorna a 5:00.
// Missoes dificeis: 60 segundos extras; desafio final permanece em 5:00.
limites_tempo_missoes = [300, 285, 270, 255, 240, 225, 240, 270, 255, 300];
tempo_restante_missao = 0;
tempo_total_missao = 0;
tempo_missao_rodando = false;
falha_missao_visivel = 0;

// Limpa tudo que pertence a missao em andamento (usado na falha por tempo e na reprovacao do final).
limpar_estado_missao = function() {
    tempo_missao_rodando = false;
    tempo_restante_missao = 0;
    missao_ativa = false;
    missao_concluida = false;
    pergunta_ativa = false;
    resultado_pergunta = "";
    selecao_ativa = false;
    preparo_ativo = false;
    minigame_ativo = false;
    corte_ativo = false;
    arroz_ativo = false;
    frango_ativo = false;
    fruta_ativo = false;
    leite_ativo = false;
    bebida_ativo = false;
    montagem_ativa = false;
    montagem_concluida = false;
    ingrediente_pendente = -1;
    setor_pendente = -1;
    setor_atual = -1;
    fruta_bonus_xp = 0;
    sacola = [];
    ingredientes_coletados = 0;
    frigorifico_verificado = false;
    pia_concluida = false;
    fogao_concluido = false;
    estacao_preparo = "";
    for (var f = 0; f < array_length(concluidos); f++) concluidos[f] = false;
};

falhar_missao_tempo = function() {
    tocar_som(snd_missao_falhou, 1);
    limpar_estado_missao();
    mensagem = "MISSAO FALHOU! TEMPO ESGOTADO! Fale com o Chef para tentar novamente.";
    mensagem_missao = "Tempo esgotado! Reinicie esta receita com o Chef.";
    falha_missao_visivel = 4;
};


// =====================================================================
// DESAFIO FINAL: erro em qualquer pergunta = reprovado
// A Chefe Sofia avisa, o jogador perde UM cargo e precisa treinar
// (missoes de reforco) ate recuperar o cargo para refazer o desafio.
// =====================================================================
final_indice = array_length(missoes) - 1;
treino_indices = [5, 6, 7, 8];   // missoes de reforco (medias/dificeis) repetidas ate recuperar o cargo
treino_pos = 0;
final_reprovado = false;          // true enquanto o jogador precisa recuperar o cargo
final_nivel_exigido = 0;          // nivel de cargo que ele precisa voltar a ter
final_aviso_ativo = false;
final_aviso_bloqueio = 0;
final_aviso_sprite = -1;
final_aviso_cargo_novo = "";
final_aviso_cargo_exigido = "";

reprovar_desafio_final = function() {
    var _nivel_antes = nivel_cargo(xp);
    limpar_estado_missao();
    indice_ingrediente_pendente = -1;

    // Rebaixa um cargo: o XP volta ao inicio do cargo anterior.
    var _nivel_novo = max(0, _nivel_antes - 1);
    xp = cargos_xp[_nivel_novo].xp;
    atualizar_cargo();
    final_reprovado = true;
    final_nivel_exigido = max(1, _nivel_antes);
    treino_pos = 0;
    indice_missao = treino_indices[treino_pos];

    // A reprovacao altera o cargo, mas preserva o mentor ate concluir uma missao.

    // Mensagem da Chefe Sofia (ultimo mentor da lista).
    var _sofia = chefs_por_nivel[array_length(chefs_por_nivel) - 1];
    final_aviso_sprite = _sofia.cruzados;
    final_aviso_cargo_novo = cargo;
    final_aviso_cargo_exigido = cargos_xp[final_nivel_exigido].nome;
    final_aviso_ativo = true;
    final_aviso_bloqueio = room_speed;
    tocar_som(snd_missao_falhou, 1);

    mensagem = "DESAFIO FINAL REPROVADO! Voce voltou ao cargo de " + cargo + ".";
    mensagem_missao = "Treine nas missoes para recuperar o cargo de " + final_aviso_cargo_exigido + ".";
    salvar_economia();
};

// Depois de cada missao de reforco: libera o final se o cargo foi recuperado.
// Retorna true quando o desafio final foi liberado.
avancar_treino_final = function() {
    if (nivel_cargo(xp) >= final_nivel_exigido) {
        indice_missao = final_indice;
        final_reprovado = false;
        return true;
    }
    treino_pos = (treino_pos + 1) mod array_length(treino_indices);
    indice_missao = treino_indices[treino_pos];
    return false;
};

// ========================================
// ANIMACOES DO CHEF
// ========================================

chef_sprite = spr_chef_normal;
chef_frame = 0;

// Velocidade dos quadros
chef_vel_anim = 0.04;

// Controle dos comportamentos
chef_estado = 0;
chef_tempo = 0;

// Duracao inicial: 4 segundos
chef_duracao = room_speed *6;


// =====================================================================
// ECONOMIA, PROGRESSAO E LOJA DE SKINS  (Integrante 2)
// Tudo que e numero de balanceamento fica neste bloco.
// =====================================================================

// ---------- CONFIGURACAO ----------
// XP total necessario para cada cargo. O XP por ingrediente (100) e o bonus
// das frutas continuam em finalizar_ingrediente; o bonus da missao vem de m.bonus.
cargos_xp = [
    { xp: 0,    nome: "Estagiario" },
    { xp: 1000, nome: "Assistente de cozinha" },
    { xp: 3000, nome: "Cozinheiro" },
    { xp: 6000, nome: "Chef de cozinha" }
];

// Se false, o XP volta a zero a cada abertura do jogo (so as moedas e a loja persistem).
persistir_xp = true;
// Cada usuario tem o proprio arquivo de save. Sem login (ex.: testando a room direto), usa "convidado".
nome_jogador = (variable_global_exists("usuario") && global.usuario != "") ? global.usuario : "convidado";
arquivo_save = "save_" + nome_jogador + ".json";

// Moedas ganhas ao concluir uma missao, conforme a dificuldade dela.
moedas_da_missao = function(_m) {
    switch (_m.nivel) {
        case "facil":   return 40;
        case "medio":   return 80;
        case "dificil": return 120;
        case "final":   return 250;
    }
    return 40;
};

// Categorias da loja e espaços de equipamento.
categorias_loja = [
    { id: "roupa",     nome: "Roupas"     },
    { id: "chapeu",    nome: "Chapeus"    },
    { id: "oculos",    nome: "Oculos"     },
    { id: "acessorio", nome: "Acessorios" }
];

// Cada item tem uma sprite por direcao (64x64, origem 32,64, 4 frames).
itens_loja = [
    { id: "padrao", nome: "Estagiario (padrao)", cat: "roupa", preco: 0,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } },
    { id: "cozinheiro", nome: "Cozinheiro", cat: "roupa", preco: 100,
      spr: { baixo: spr_skin_cozinheiro_baixo, cima: spr_skin_cozinheiro_cima, direita: spr_skin_cozinheiro_direita, esquerda: spr_skin_cozinheiro_esquerda } },
    { id: "urbano", nome: "Urbano", cat: "roupa", preco: 150,
      spr: { baixo: spr_skin_urbano_baixo, cima: spr_skin_urbano_cima, direita: spr_skin_urbano_direita, esquerda: spr_skin_urbano_esquerda } },
    { id: "oriental", nome: "Oriental", cat: "roupa", preco: 200,
      spr: { baixo: spr_skin_oriental_baixo, cima: spr_skin_oriental_cima, direita: spr_skin_oriental_direita, esquerda: spr_skin_oriental_esquerda } },
    { id: "academico", nome: "Academico", cat: "roupa", preco: 250,
      spr: { baixo: spr_skin_academico_baixo, cima: spr_skin_academico_cima, direita: spr_skin_academico_direita, esquerda: spr_skin_academico_esquerda } },
    { id: "lendario", nome: "Lendario", cat: "roupa", preco: 400,
      spr: { baixo: spr_skin_lendario_baixo, cima: spr_skin_lendario_cima, direita: spr_skin_lendario_direita, esquerda: spr_skin_lendario_esquerda } }

    // ---- ACESSORIOS (um por slot; podem ser usados juntos com qualquer roupa) ----
    ,{ id: "gorro_natal", nome: "Gorro de Natal", cat: "chapeu", preco: 120,
      spr: { baixo: spr_acessorio_gorro_natal_baixo, cima: spr_acessorio_gorro_natal_cima, direita: spr_acessorio_gorro_natal_direita, esquerda: spr_acessorio_gorro_natal_esquerda } },
    { id: "fone_ouvido", nome: "Fone de ouvido", cat: "chapeu", preco: 120,
      spr: { baixo: spr_acessorio_fone_ouvido_baixo, cima: spr_acessorio_fone_ouvido_cima, direita: spr_acessorio_fone_ouvido_direita, esquerda: spr_acessorio_fone_ouvido_esquerda } },
    { id: "bone_azul", nome: "Bone Azul", cat: "chapeu", preco: 140,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } },
    { id: "cartola_preta", nome: "Cartola Preta", cat: "chapeu", preco: 200,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } },
    { id: "oculos_redondos", nome: "Oculos Redondos", cat: "oculos", preco: 90,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } },
    { id: "oculos_retangulares", nome: "Oculos Retangulares", cat: "oculos", preco: 120,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } },
    { id: "tenis_colorido", nome: "Tenis Colorido", cat: "acessorio", preco: 150,
      spr: { baixo: spr_acessorio_tenis_colorido_baixo, cima: spr_acessorio_tenis_colorido_cima, direita: spr_acessorio_tenis_colorido_direita, esquerda: spr_acessorio_tenis_colorido_esquerda } },
    { id: "tenis_esportivo", nome: "Tenis Esportivo", cat: "acessorio", preco: 180,
      spr: { baixo: spr_acessorio_tenis_colorido_baixo, cima: spr_acessorio_tenis_colorido_cima, direita: spr_acessorio_tenis_colorido_direita, esquerda: spr_acessorio_tenis_colorido_esquerda } },
    { id: "gravata_borboleta", nome: "Gravata Borboleta", cat: "acessorio", preco: 110,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } },
    { id: "relogio_pulso", nome: "Relogio de Pulso", cat: "acessorio", preco: 160,
      spr: { baixo: spr_player_baixo, cima: spr_player_cima, direita: spr_player_direita, esquerda: spr_player_esquerda } }
];

// ---------- ESTADO E SAVE ----------
moedas_ganhas_missao = 0;
aviso_cargo = "";
aviso_cargo_tempo = 0;
loja_aberta = false;
loja_cat = 0;
loja_sel = 0;
loja_msg = "";

economia_estado_inicial = function() {
    return {
        xp: 0,
        moedas: 0,
        missao: 0,
        mentor_nivel: -1,
        perguntas_usadas: [],
        perguntas_ultimas: [],
        final_reprovado: false,
        final_nivel_exigido: 0,
        comprados: ["padrao"],
        equipado: { roupa: "padrao", chapeu: "", oculos: "", acessorio: "" }
    };
};

carregar_economia = function() {
    var _s = economia_estado_inicial();
    if (!file_exists(arquivo_save)) return _s;
    try {
        var _f = file_text_open_read(arquivo_save);
        var _txt = "";
        while (!file_text_eof(_f)) { _txt += file_text_read_string(_f); file_text_readln(_f); }
        file_text_close(_f);
        var _d = json_parse(_txt);
        if (is_struct(_d)) {
            if (variable_struct_exists(_d, "perguntas_usadas") && is_array(_d.perguntas_usadas)) {
                for (var h = 0; h < array_length(_d.perguntas_usadas); h++) {
                    var _idx = _d.perguntas_usadas[h];
                    if (is_real(_idx) && _idx == floor(_idx) && _idx >= 0 && _idx < array_length(banco_perguntas) && !array_contains(_s.perguntas_usadas, _idx)) array_push(_s.perguntas_usadas, _idx);
                }
            }
            if (variable_struct_exists(_d, "perguntas_ultimas") && is_array(_d.perguntas_ultimas)) {
                for (var h2 = 0; h2 < array_length(_d.perguntas_ultimas); h2++) {
                    var _reg = _d.perguntas_ultimas[h2];
                    if (!is_struct(_reg)) continue;
                    if (!variable_struct_exists(_reg, "chave") || !variable_struct_exists(_reg, "indice")) continue;
                    if (!is_string(_reg.chave) || !is_real(_reg.indice)) continue;
                    if (_reg.indice != floor(_reg.indice) || _reg.indice < 0 || _reg.indice >= array_length(banco_perguntas)) continue;
                    var _q = banco_perguntas[_reg.indice];
                    if (_reg.chave == string(_q.estacao) + ":" + _q.nivel) array_push(_s.perguntas_ultimas, _reg);
                }
            }
            if (variable_struct_exists(_d, "mentor_nivel") && is_real(_d.mentor_nivel)) _s.mentor_nivel = _d.mentor_nivel;
            if (variable_struct_exists(_d, "xp") && is_real(_d.xp)) _s.xp = _d.xp;
            if (variable_struct_exists(_d, "moedas") && is_real(_d.moedas)) _s.moedas = _d.moedas;
            if (variable_struct_exists(_d, "missao") && is_real(_d.missao)) _s.missao = _d.missao;
            if (variable_struct_exists(_d, "final_reprovado") && (is_bool(_d.final_reprovado) || is_real(_d.final_reprovado))) _s.final_reprovado = (_d.final_reprovado != 0);
            if (variable_struct_exists(_d, "final_nivel_exigido") && is_real(_d.final_nivel_exigido)) _s.final_nivel_exigido = _d.final_nivel_exigido;
            // Índice 6 passa a abrir a nova missão. Quem já avançou mantém seu progresso.
            if (!variable_struct_exists(_d, "versao_campanha") && _s.missao >= 7 && _s.missao <= 9) {
                _s.missao++;
            }
            if (variable_struct_exists(_d, "comprados") && is_array(_d.comprados)) {
                for (var i = 0; i < array_length(_d.comprados); i++) {
                    if (!array_contains(_s.comprados, _d.comprados[i])) array_push(_s.comprados, _d.comprados[i]);
                }
            }
            if (variable_struct_exists(_d, "equipado") && is_struct(_d.equipado)) {
                var _cats = ["roupa", "chapeu", "oculos", "acessorio"];
                for (var c = 0; c < array_length(_cats); c++) {
                    if (!variable_struct_exists(_d.equipado, _cats[c])) continue;
                    var _v = variable_struct_get(_d.equipado, _cats[c]);
                    // so aceita item que o jogador realmente tem
                    if (is_string(_v) && array_contains(_s.comprados, _v)) variable_struct_set(_s.equipado, _cats[c], _v);
                }
            }
        }
    } catch (_e) {
        // arquivo corrompido: comeca do zero
        _s = economia_estado_inicial();
    }
    // Migra a mascara antiga para o primeiro modelo, preservando compras e equipamento.
    for (var mi = 0; mi < array_length(_s.comprados); mi++) {
        if (_s.comprados[mi] == "mascara_preta") _s.comprados[mi] = "oculos_redondos";
    }
    if (_s.equipado.oculos == "mascara_preta") _s.equipado.oculos = "oculos_redondos";
    // Saves antigos podiam ter varios acessorios: mantem apenas o primeiro.
    var _achou_acess = false;
    var _cats_a = ["chapeu", "oculos", "acessorio"];
    for (var ca = 0; ca < array_length(_cats_a); ca++) {
        if (variable_struct_get(_s.equipado, _cats_a[ca]) == "") continue;
        if (_achou_acess) variable_struct_set(_s.equipado, _cats_a[ca], "");
        else _achou_acess = true;
    }
    return _s;
};

salvar_economia = function() {
    var _d = {
        xp: persistir_xp ? xp : 0,
        moedas: global.save.moedas,
        missao: indice_missao,
        mentor_nivel: persistir_xp ? mentor_nivel : 0,
        perguntas_usadas: perguntas_usadas,
        perguntas_ultimas: perguntas_ultimas,
        final_reprovado: final_reprovado,
        final_nivel_exigido: final_nivel_exigido,
        versao_campanha: 2,
        comprados: global.save.comprados,
        equipado: global.save.equipado
    };
    var _f = file_text_open_write(arquivo_save);
    file_text_write_string(_f, json_stringify(_d));
    file_text_close(_f);
};

// ---------- XP E CARGO ----------
nivel_cargo = function(_xp) {
    var _i = 0;
    for (var n = 0; n < array_length(cargos_xp); n++) {
        if (_xp >= cargos_xp[n].xp) _i = n;
    }
    return _i;
};

atualizar_cargo = function() {
    cargo = cargos_xp[nivel_cargo(xp)].nome;
};

// Faixa de XP do cargo atual, usada pela barra de XP do HUD.
xp_faixa = function() {
    var _i = nivel_cargo(xp);
    if (_i >= array_length(cargos_xp) - 1) {
        return { inicio: cargos_xp[_i].xp, meta: cargos_xp[_i].xp, maximo: true };
    }
    return { inicio: cargos_xp[_i].xp, meta: cargos_xp[_i + 1].xp, maximo: false };
};

ganhar_xp = function(_qtd) {
    xp += _qtd;
    atualizar_cargo();
    salvar_economia();
};

// A promocao do mentor ocorre somente apos a conclusao da receita.
atualizar_mentor_apos_missao = function() {
    if (missao_ativa || !missao_concluida) return;
    var _novo = nivel_cargo(xp);
    if (_novo == mentor_nivel) return;
    var _antes = mentor_nivel;
    mentor_nivel = _novo;
    chef_sprite = chef_sprite_do_estado(chef_estado);
    chef_frame = 0;
    chef_tempo = 0;
    tocar_musica_do_mentor();
    if (_novo > _antes) {
        aviso_cargo = "NOVO CARGO: " + cargo + "!   Mentor: " + chef_atual().nome;
        aviso_cargo_tempo = room_speed * 4;
        tocar_som(snd_cargo, 1);
    }
};

// ---------- MOEDAS ----------
ganhar_moedas = function(_qtd) {
    global.save.moedas += _qtd;
    salvar_economia();
};

gastar_moedas = function(_qtd) {
    if (global.save.moedas < _qtd) return false;
    global.save.moedas -= _qtd;
    salvar_economia();
    return true;
};

// ---------- ITENS: COMPRA, EQUIPAR, DESEQUIPAR ----------
item_buscar = function(_id) {
    for (var i = 0; i < array_length(itens_loja); i++) {
        if (itens_loja[i].id == _id) return itens_loja[i];
    }
    return undefined;
};

itens_da_categoria = function(_cat) {
    var _lista = [];
    for (var i = 0; i < array_length(itens_loja); i++) {
        if (itens_loja[i].cat == _cat) array_push(_lista, itens_loja[i]);
    }
    return _lista;
};

item_comprado = function(_id) {
    return array_contains(global.save.comprados, _id);
};

item_equipado = function(_id) {
    var _it = item_buscar(_id);
    if (_it == undefined) return false;
    return variable_struct_get(global.save.equipado, _it.cat) == _id;
};

item_equipar = function(_id) {
    if (!item_comprado(_id)) return { ok: false, erro: "Compre o item primeiro." };
    var _it = item_buscar(_id);
    // TRAVA: so um acessorio por vez (chapeu, oculos e acessorio disputam o mesmo espaco).
    // A roupa (skin) tem espaco proprio e fica guardada enquanto um acessorio estiver em uso.
    var _trocou = "";
    if (_it.cat != "roupa") {
        var _cats_acess = ["chapeu", "oculos", "acessorio"];
        for (var c = 0; c < array_length(_cats_acess); c++) {
            var _atual = variable_struct_get(global.save.equipado, _cats_acess[c]);
            if (_atual != "" && _atual != _id) {
                var _ant = item_buscar(_atual);
                if (_ant != undefined) _trocou = _ant.nome;
            }
            variable_struct_set(global.save.equipado, _cats_acess[c], "");
        }
    }
    variable_struct_set(global.save.equipado, _it.cat, _id);
    salvar_economia();
    return { ok: true, msg: (_trocou != "") ? ("Equipado! Trocou " + _trocou + " (um acessorio por vez).") : "Equipado!" };
};

item_desequipar = function(_cat) {
    // roupa volta para o visual padrao; as demais categorias ficam vazias
    variable_struct_set(global.save.equipado, _cat, (_cat == "roupa") ? "padrao" : "");
    salvar_economia();
};

item_comprar = function(_id) {
    var _it = item_buscar(_id);
    if (_it == undefined)     return { ok: false, erro: "Item nao existe." };
    if (item_comprado(_id))   return { ok: false, erro: "Voce ja tem este item." };
    if (!gastar_moedas(_it.preco)) return { ok: false, erro: "Moedas insuficientes." };
    array_push(global.save.comprados, _id);
    salvar_economia();
    item_equipar(_id); // ao comprar, ja equipa
    return { ok: true, msg: "Comprado e equipado!" };
};

// Enter na loja: equipa se estiver sem usar, tira se estiver equipado.
item_alternar = function(_id) {
    if (!item_equipado(_id)) return item_equipar(_id);
    var _it = item_buscar(_id);
    if (_id == "padrao") return { ok: false, erro: "Este ja e o visual padrao." };
    item_desequipar(_it.cat);
    return { ok: true, msg: "Removido." };
};

// ---------- DESENHO DO PERSONAGEM COM OS ITENS EQUIPADOS ----------
dir_do_sprite = function(_spr) {
    if (_spr == spr_player_cima) return "cima";
    if (_spr == spr_player_direita) return "direita";
    if (_spr == spr_player_esquerda) return "esquerda";
    return "baixo";
};

// _equip: struct { roupa, chapeu, oculos, acessorio } com os ids equipados.
// Mostra SOMENTE um sprite: o do acessorio equipado (se houver) ou, sem acessorio, o da skin.
// Os sprites de acessorio ja trazem o personagem completo, entao nao se sobrepoe a skin.
desenhar_personagem = function(_x, _y, _esc, _dir, _frame, _equip) {
    var _id = "";
    var _cats_acess = ["chapeu", "oculos", "acessorio"];
    for (var i = 0; i < array_length(_cats_acess); i++) {
        var _a = variable_struct_get(_equip, _cats_acess[i]);
        if (_a != "") { _id = _a; break; }
    }
    if (_id == "") {
        _id = variable_struct_get(_equip, "roupa");
        if (_id == "") _id = "padrao";
    }
    var _it = item_buscar(_id);
    if (_it == undefined) return;
    var _spr_item = variable_struct_get(_it.spr, _dir);
    draw_sprite_ext(_spr_item, _frame, _x, _y, _esc, _esc, 0, c_white, 1);
    // Acessorios desenhados sobre o sprite base; a gravata nao aparece por tras.
    if (_id == "gravata_borboleta" || _id == "relogio_pulso") {
        var _acc_color = draw_get_color();
        var _acc_alpha = draw_get_alpha();
        draw_set_alpha(1);
        if (_id == "gravata_borboleta" && _dir != "cima") {
            var _tie_x = _x + ((_dir == "direita") ? 9 : ((_dir == "esquerda") ? -9 : 0)) * _esc;
            var _tie_y = _y - 27 * _esc;
            draw_set_color(make_color_rgb(95, 18, 35));
            if (_dir != "direita") draw_triangle(_tie_x - 7 * _esc, _tie_y - 4 * _esc,
                _tie_x, _tie_y, _tie_x - 7 * _esc, _tie_y + 4 * _esc, false);
            if (_dir != "esquerda") draw_triangle(_tie_x + 7 * _esc, _tie_y - 4 * _esc,
                _tie_x, _tie_y, _tie_x + 7 * _esc, _tie_y + 4 * _esc, false);
            draw_set_color(make_color_rgb(198, 49, 65));
            draw_rectangle(_tie_x - 2 * _esc, _tie_y - 2 * _esc,
                _tie_x + 2 * _esc, _tie_y + 2 * _esc, false);
        }
        if (_id == "relogio_pulso") {
            // Pulso visivel conforme a direcao; acompanha a oscilacao do passo.
            var _wrist_x = _x + ((_dir == "esquerda") ? -10 : ((_dir == "direita") ? 7 : 13)) * _esc;
            var _wrist_y = _y - (19 + ((_frame mod 2) == 0 ? 0 : 1)) * _esc;
            draw_set_color(make_color_rgb(35, 39, 45));
            draw_rectangle(_wrist_x - 3 * _esc, _wrist_y - 4 * _esc,
                _wrist_x + 3 * _esc, _wrist_y + 4 * _esc, false);
            draw_set_color(make_color_rgb(220, 185, 94));
            draw_circle(_wrist_x, _wrist_y, 3.5 * _esc, false);
            draw_set_color(make_color_rgb(32, 52, 69));
            draw_circle(_wrist_x, _wrist_y, 2.5 * _esc, false);
            draw_set_color(c_white);
            draw_line(_wrist_x, _wrist_y, _wrist_x, _wrist_y - 1.5 * _esc);
            draw_line(_wrist_x, _wrist_y, _wrist_x + 1.5 * _esc, _wrist_y);
        }
        draw_set_color(_acc_color);
        draw_set_alpha(_acc_alpha);
    }
    // Chapeus adicionais: desenho sobre o sprite base, com aba por direcao.
    if (_id == "bone_azul" || _id == "cartola_preta") {
        var _hat_color = draw_get_color();
        var _hat_alpha = draw_get_alpha();
        var _hat_y = _y - 49 * _esc;
        draw_set_alpha(1);
        if (_id == "bone_azul") {
            draw_set_color(make_color_rgb(24, 47, 85));
            draw_roundrect(_x - 14 * _esc, _hat_y - 10 * _esc,
                _x + 14 * _esc, _hat_y + 4 * _esc, false);
            draw_set_color(make_color_rgb(55, 116, 195));
            draw_roundrect(_x - 12 * _esc, _hat_y - 8 * _esc,
                _x + 12 * _esc, _hat_y + 2 * _esc, false);
            draw_set_color(make_color_rgb(24, 47, 85));
            var _aba_x = (_dir == "direita") ? 7 : ((_dir == "esquerda") ? -7 : 0);
            if (_dir != "cima") {
                draw_ellipse(_x + (_aba_x - 12) * _esc, _hat_y,
                    _x + (_aba_x + 12) * _esc, _hat_y + 6 * _esc, false);
                draw_set_color(make_color_rgb(73, 141, 218));
                draw_line_width(_x + (_aba_x - 8) * _esc, _hat_y + 2 * _esc,
                    _x + (_aba_x + 8) * _esc, _hat_y + 2 * _esc, max(1, _esc));
            } else {
                draw_set_color(make_color_rgb(110, 157, 210));
                draw_rectangle(_x - 4 * _esc, _hat_y, _x + 4 * _esc, _hat_y + 2 * _esc, false);
            }
        } else {
            draw_set_color(make_color_rgb(18, 19, 25));
            draw_rectangle(_x - 11 * _esc, _hat_y - 19 * _esc,
                _x + 11 * _esc, _hat_y + 1 * _esc, false);
            draw_set_color(make_color_rgb(58, 59, 70));
            draw_rectangle(_x - 9 * _esc, _hat_y - 17 * _esc,
                _x - 6 * _esc, _hat_y - 5 * _esc, false);
            draw_set_color(make_color_rgb(155, 45, 58));
            draw_rectangle(_x - 11 * _esc, _hat_y - 5 * _esc,
                _x + 11 * _esc, _hat_y, false);
            draw_set_color(make_color_rgb(18, 19, 25));
            draw_ellipse(_x - 17 * _esc, _hat_y - 1 * _esc,
                _x + 17 * _esc, _hat_y + 5 * _esc, false);
        }
        draw_set_color(_hat_color);
        draw_set_alpha(_hat_alpha);
    }
    // Tenis esportivo: recolore apenas a faixa inferior do sprite original,
    // preservando os pixels transparentes e os quadros de caminhada.
    if (_id == "tenis_esportivo") {
        var _shoe_top = 51;
        var _shoe_h = sprite_get_height(_spr_item) - _shoe_top;
        draw_sprite_part_ext(_spr_item, _frame, 0, _shoe_top,
            sprite_get_width(_spr_item), _shoe_h,
            _x - sprite_get_xoffset(_spr_item) * _esc,
            _y + (_shoe_top - sprite_get_yoffset(_spr_item)) * _esc,
            _esc, _esc, make_color_rgb(105, 165, 235), 1);
    }
    // Oculos desenhados sobre o rosto do sprite base, sem a antiga mascara.
    // Na vista traseira as lentes ficam ocultas.
    if ((_id == "oculos_redondos" || _id == "oculos_retangulares") && _dir != "cima") {
        var _cor_ant = draw_get_color();
        var _alpha_ant = draw_get_alpha();
        var _redondo = (_id == "oculos_redondos");
        var _cy = _y - 37 * _esc;
        var _r = 4 * _esc;
        var _cx1 = _x - 6 * _esc;
        var _cx2 = _x + 6 * _esc;
        if (_dir == "direita") { _cx1 = _x + 8 * _esc; _cx2 = _cx1; }
        if (_dir == "esquerda") { _cx1 = _x - 8 * _esc; _cx2 = _cx1; }
        draw_set_alpha(0.30);
        draw_set_color(make_color_rgb(165, 217, 232));
        for (var gi = 0; gi < ((_dir == "baixo") ? 2 : 1); gi++) {
            var _cx = (gi == 0) ? _cx1 : _cx2;
            if (_redondo) draw_circle(_cx, _cy, _r, false);
            else draw_rectangle(_cx - _r, _cy - 3 * _esc, _cx + _r, _cy + 3 * _esc, false);
        }
        draw_set_alpha(1);
        draw_set_color(_redondo ? make_color_rgb(38, 29, 24) : make_color_rgb(35, 61, 88));
        for (var gi = 0; gi < ((_dir == "baixo") ? 2 : 1); gi++) {
            var _cx = (gi == 0) ? _cx1 : _cx2;
            if (_redondo) draw_circle(_cx, _cy, _r, true);
            else draw_rectangle(_cx - _r, _cy - 3 * _esc, _cx + _r, _cy + 3 * _esc, true);
        }
        if (_dir == "baixo") draw_line_width(_cx1 + _r, _cy, _cx2 - _r, _cy, max(1, _esc));
        else draw_line_width(_cx1, _cy, _x, _cy - _esc, max(1, _esc));
        draw_set_color(_cor_ant);
        draw_set_alpha(_alpha_ant);
    }
};

// ---------- LOJA: ABRIR E NAVEGAR (chamada todo frame no Step) ----------
economia_step = function() {
    if (aviso_cargo_tempo > 0) aviso_cargo_tempo--;

    if (!loja_aberta) {
        // Abre enquanto o jogador esta livre na cozinha.
        if (keyboard_check_pressed(ord("L")) && !pergunta_ativa && !preparo_ativo && !selecao_ativa) {
            loja_aberta = true;
            tocar_som(snd_loja_abrir, 0.8);
            loja_cat = 0;
            loja_sel = 0;
            loja_msg = "";
        }
        return;
    }

    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("L"))) {
        tocar_som(snd_menu_nav, 0.6);
        loja_aberta = false;
        return;
    }

    var _nc = array_length(categorias_loja);
    if (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) {
        loja_cat = (loja_cat + 1) mod _nc; loja_sel = 0; loja_msg = ""; tocar_som(snd_menu_nav, 0.5);
    }
    if (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"))) {
        loja_cat = (loja_cat - 1 + _nc) mod _nc; loja_sel = 0; loja_msg = ""; tocar_som(snd_menu_nav, 0.5);
    }

    var _lista = itens_da_categoria(categorias_loja[loja_cat].id);
    var _n = array_length(_lista);
    if (_n == 0) return;

    if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) { loja_sel = (loja_sel + 1) mod _n; loja_msg = ""; tocar_som(snd_menu_nav, 0.5); }
    if (keyboard_check_pressed(vk_up)   || keyboard_check_pressed(ord("W"))) { loja_sel = (loja_sel - 1 + _n) mod _n; loja_msg = ""; tocar_som(snd_menu_nav, 0.5); }

    if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) {
        var _it = _lista[loja_sel];
        var _era = item_comprado(_it.id);
        var _r = _era ? item_alternar(_it.id) : item_comprar(_it.id);
        loja_msg = _r.ok ? _r.msg : _r.erro;
        if (!_r.ok) tocar_som(snd_erro, 0.6);
        else if (!_era) tocar_som(snd_moeda, 0.9);   // compra
        else tocar_som(snd_menu_ok, 0.7);            // equipar / remover
    }
};

// ---------- INICIALIZACAO ----------
global.save = carregar_economia();
perguntas_usadas = global.save.perguntas_usadas;
perguntas_ultimas = global.save.perguntas_ultimas;
xp = persistir_xp ? global.save.xp : 0;
// Saves antigos usam o nivel atual; novos saves preservam o mentor confirmado.
mentor_nivel = persistir_xp && global.save.mentor_nivel >= 0 ? clamp(floor(global.save.mentor_nivel), 0, array_length(cargos_xp) - 1) : nivel_cargo(xp);
atualizar_cargo();
// Retoma da missao salva. Se o jogador ja tinha terminado todas, comeca um novo ciclo (XP, moedas e itens ficam).
indice_missao = global.save.missao;
if (indice_missao < 0 || indice_missao >= array_length(missoes)) indice_missao = 0;
// Retoma o treino de quem foi reprovado no desafio final.
final_reprovado = global.save.final_reprovado;
final_nivel_exigido = global.save.final_nivel_exigido;
if (final_reprovado) {
    if (mentor_nivel >= final_nivel_exigido && nivel_cargo(xp) >= final_nivel_exigido) { indice_missao = final_indice; final_reprovado = false; }
    else {
        treino_pos = 0;
        for (var i_tr = 0; i_tr < array_length(treino_indices); i_tr++) if (treino_indices[i_tr] == indice_missao) treino_pos = i_tr;
        indice_missao = treino_indices[treino_pos];
    }
}


// =====================================================================
// MENTOR POR NIVEL: o chef da cozinha muda conforme o cargo do jogador
// Ordem = nivel do cargo (0 Estagiario, 1 Assistente, 2 Cozinheiro, 3 Chef).
// Para trocar a ordem, basta reordenar os itens da lista.
// =====================================================================
chefs_por_nivel = [
    { nome: "CHEF",    musica: mus_cozinha, normal: spr_chef_normal,    pensando: spr_chef_pensando,    orientando: spr_chef_orientando,    cruzados: spr_chef_bracos_cruzados },
    { nome: "GENNARO", musica: mus_cozinha_gennaro, normal: spr_gennaro_normal, pensando: spr_gennaro_pensando, orientando: spr_gennaro_orientando, cruzados: spr_gennaro_bracos_cruzados },
    { nome: "HIRO",    musica: mus_cozinha_hiro, normal: spr_hiro_normal,    pensando: spr_hiro_pensando,    orientando: spr_hiro_orientando,    cruzados: spr_hiro_bracos_cruzados },
    { nome: "SOFIA",   musica: mus_cozinha_sofia, normal: spr_sofia_normal,   pensando: spr_sofia_pensando,   orientando: spr_sofia_orientando,   cruzados: spr_sofia_bracos_cruzados }
];

chef_atual = function() {
    return chefs_por_nivel[min(mentor_nivel, array_length(chefs_por_nivel) - 1)];
};

// Estados da animacao: 0 normal, 1 pensando, 2 orientando, 3 bracos cruzados
chef_sprite_do_estado = function(_estado) {
    var _c = chef_atual();
    switch (_estado) {
        case 1: return _c.pensando;
        case 2: return _c.orientando;
        case 3: return _c.cruzados;
    }
    return _c.normal;
};

tocar_musica_do_mentor = function() {
    var _asset = chef_atual().musica;
    if (_asset == musica_asset_atual) return;

    var _anterior = musica_cozinha;
    musica_cozinha = audio_play_sound(_asset, 1, true);
    musica_asset_atual = _asset;
    musica_volume_alvo = volume_musica_cozinha();

    if (_anterior == -1) {
        audio_sound_gain(musica_cozinha, musica_volume_alvo, 0);
        return;
    }

    parar_som(musica_antiga);
    musica_antiga = _anterior;
    musica_antiga_ate = current_time + 800;
    musica_entrada_ate = current_time + 1200;
    audio_sound_gain(musica_antiga, 0, 800);
    audio_sound_gain(musica_cozinha, 0, 0);
    audio_sound_gain(musica_cozinha, musica_volume_alvo, 1200);
};

// Ao abrir o jogo, ja comeca com o mentor do nivel salvo
chef_sprite = chef_sprite_do_estado(chef_estado);
tocar_musica_do_mentor();


// =====================================================================
// TEMA DA COZINHA POR NIVEL: as cores mudam junto com o cargo e o mentor
// Ordem = nivel do cargo (0 Estagiario, 1 Assistente, 2 Cozinheiro, 3 Chef).
// Cada tema: fundo (parede de tras), piso, junta (linhas do piso), madeira (bordas).
// =====================================================================
temas_cozinha = [
    { fundo: make_color_rgb(239, 231, 211), piso: make_color_rgb(218, 204, 178), junta: make_color_rgb(194, 178, 153), madeira: make_color_rgb(113, 81, 58) },
    { fundo: make_color_rgb(246, 224, 204), piso: make_color_rgb(218, 170, 134), junta: make_color_rgb(184, 130, 98),  madeira: make_color_rgb(128, 62, 42) },
    { fundo: make_color_rgb(228, 238, 222), piso: make_color_rgb(176, 202, 170), junta: make_color_rgb(138, 166, 134), madeira: make_color_rgb(76, 62, 46) },
    { fundo: make_color_rgb(228, 231, 242), piso: make_color_rgb(168, 178, 202), junta: make_color_rgb(128, 139, 168), madeira: make_color_rgb(62, 48, 78) }
];
tema_atual = temas_cozinha[min(mentor_nivel, array_length(temas_cozinha) - 1)];
tema_cor_fundo   = tema_atual.fundo;
tema_cor_piso    = tema_atual.piso;
tema_cor_junta   = tema_atual.junta;
tema_cor_madeira = tema_atual.madeira;
tema_velocidade = 0.05; // 0 a 1: quanto maior, mais rapida a transicao


// =====================================================================
// FICHA NUTRICIONAL DO PRATO (aparece ao concluir a receita)
// Mostra calorias, nutrientes e beneficios de cada ingrediente usado,
// os grupos alimentares presentes e uma dica final.
// Para incluir um alimento novo, adicione uma linha em info_nutricional
// com o MESMO nome usado em banco_ingredientes.
// =====================================================================
info_nutricional = [
    { nome: "Arroz",           nutrientes: "Carboidratos",                          beneficio: "Fonte de energia para o dia a dia" },
    { nome: "Arroz integral",  nutrientes: "Carboidratos, fibras, vitaminas B",     beneficio: "Energia com mais saciedade; ajuda o intestino" },
    { nome: "Frango",          nutrientes: "Proteinas, vitaminas do complexo B",    beneficio: "Ajuda a construir e recuperar os musculos" },
    { nome: "Peixe",           nutrientes: "Proteinas, omega-3, vitaminas",         beneficio: "Bom para o coracao e para o cerebro" },
    { nome: "Ovo",             nutrientes: "Proteinas, vitaminas B12 e D, colina",  beneficio: "Ajuda os musculos e o funcionamento do cerebro" },
    { nome: "Feijao",          nutrientes: "Proteina vegetal, fibras, ferro",       beneficio: "Ajuda a evitar anemia e da saciedade" },
    { nome: "Lentilha",        nutrientes: "Proteina vegetal, fibras, ferro",       beneficio: "Ajuda a evitar anemia e da saciedade" },
    { nome: "Aveia",           nutrientes: "Fibras, carboidratos, magnesio",        beneficio: "Da saciedade e ajuda no controle do colesterol" },
    { nome: "Brocolis",        nutrientes: "Fibras, vitamina C, vitamina K, folato", beneficio: "Reforca a imunidade e ajuda o intestino" },
    { nome: "Cenoura",         nutrientes: "Betacaroteno (vitamina A), fibras",     beneficio: "Cuida da visao e da pele" },
    { nome: "Tomate",          nutrientes: "Licopeno, vitamina C, potassio",        beneficio: "Antioxidante que protege as celulas" },
    { nome: "Abobrinha",       nutrientes: "Agua, fibras, potassio",                beneficio: "Leve e hidratante, com poucas calorias" },
    { nome: "Pepino",          nutrientes: "Agua, potassio, vitamina K",            beneficio: "Hidrata e tem pouquissimas calorias" },
    { nome: "Batata",          nutrientes: "Carboidratos, potassio, vitamina C",    beneficio: "Fornece energia e potassio para os musculos" },
    { nome: "Batata-doce",     nutrientes: "Carboidratos, fibras, betacaroteno",    beneficio: "Fornece energia e vitamina A para a visao" },
    { nome: "Banana",          nutrientes: "Potassio, carboidratos, vitamina B6",   beneficio: "Da energia e ajuda o funcionamento dos musculos" },
    { nome: "Maca",            nutrientes: "Fibras, vitamina C, antioxidantes",     beneficio: "Da saciedade e ajuda o intestino" },
    { nome: "Morango",         nutrientes: "Vitamina C, antioxidantes, fibras",     beneficio: "Protege as celulas e reforca a imunidade" },
    { nome: "Manga",           nutrientes: "Vitaminas A e C, fibras",               beneficio: "Protege a visao e reforca a imunidade" },
    { nome: "Laranja",         nutrientes: "Vitamina C, fibras, folato",            beneficio: "Reforca a imunidade e ajuda a absorver ferro" },
    { nome: "Leite",           nutrientes: "Calcio, proteinas, vitamina B12",       beneficio: "Fortalece ossos e dentes" },
    { nome: "Iogurte",         nutrientes: "Calcio, proteinas, bacterias boas",     beneficio: "Fortalece os ossos e ajuda a digestao" },
    { nome: "Queijo branco",   nutrientes: "Calcio, proteinas",                     beneficio: "Fortalece ossos e dentes" },
    { nome: "Agua",            nutrientes: "Agua",                                  beneficio: "Hidrata o corpo, sem nenhuma caloria" },
    { nome: "Suco de laranja", nutrientes: "Vitamina C, acucares naturais",         beneficio: "Reforca a imunidade; melhor sem acucar extra" }
];

// Beneficio de cada grupo alimentar presente no prato (ordem de exibicao).
beneficios_grupos = [
    { grupo: "carboidrato", texto: "Carboidrato: energia para o corpo e o cerebro." },
    { grupo: "proteina",    texto: "Proteina: constroi e recupera os musculos." },
    { grupo: "vegetal",     texto: "Vegetal: vitaminas, minerais e fibras para a imunidade." },
    { grupo: "fruta",       texto: "Fruta: vitaminas e antioxidantes que protegem as celulas." },
    { grupo: "fibra",       texto: "Fibra: da saciedade e ajuda o intestino a funcionar." },
    { grupo: "laticinio",   texto: "Laticinio: calcio para ossos e dentes fortes." },
    { grupo: "bebida",      texto: "Bebida: hidratacao para o corpo funcionar bem." }
];

ficha_ativa = false;
ficha_bloqueio = 0;
ficha_nome = "";
ficha_itens = [];
ficha_total_kcal = 0;
ficha_grupos = [];
ficha_veredito = "";

buscar_info_nutricional = function(_nome) {
    for (var i = 0; i < array_length(info_nutricional); i++) {
        if (info_nutricional[i].nome == _nome) return info_nutricional[i];
    }
    return { nome: _nome, nutrientes: "Nutrientes variados", beneficio: "Contribui para uma alimentacao variada" };
};

// Monta a ficha a partir da sacola (chamar ANTES de esvaziar a sacola).
montar_ficha_nutricional = function(_nome_receita) {
    ficha_nome = _nome_receita;
    ficha_itens = [];
    ficha_total_kcal = 0;
    ficha_grupos = [];
    for (var i = 0; i < array_length(sacola); i++) {
        var a = buscar_alimento(sacola[i]);
        if (is_undefined(a)) continue;
        var info = buscar_info_nutricional(a.nome);
        ficha_total_kcal += a.kcal;
        array_push(ficha_itens, { nome: a.nome, kcal: a.kcal, nutrientes: info.nutrientes, beneficio: info.beneficio });
        for (var g = 0; g < array_length(a.grupos); g++) {
            if (!array_contains(ficha_grupos, a.grupos[g])) array_push(ficha_grupos, a.grupos[g]);
        }
    }
    var tem_carb = array_contains(ficha_grupos, "carboidrato");
    var tem_prot = array_contains(ficha_grupos, "proteina");
    var tem_veg  = array_contains(ficha_grupos, "vegetal");
    if (tem_carb && tem_prot && tem_veg) ficha_veredito = "Prato equilibrado: energia, proteina e vegetais!";
    else if (!tem_veg)  ficha_veredito = "Dica: uma refeicao completa tambem inclui vegetais.";
    else if (!tem_prot) ficha_veredito = "Dica: uma refeicao completa tambem inclui proteinas.";
    else                ficha_veredito = "Dica: uma refeicao completa tambem inclui carboidratos.";
    ficha_ativa = true;
    ficha_bloqueio = 20; // evita fechar sem querer logo ao abrir
};


// =====================================================================
// BONUS DE RAPIDEZ: quanto mais rapido terminar a missao, mais moedas.
// Bonus = moedas base x (tempo restante / tempo total) x bonus_velocidade_max,
// arredondado para multiplos de 5. Ex.: missao de 80 moedas terminada com 60%
// do tempo sobrando rende 80 + 50 = 130 moedas (com bonus_velocidade_max = 1).
// Aumente bonus_velocidade_max para premiar mais a rapidez (ou 0 para desligar).
// =====================================================================
bonus_velocidade_max = 1.0;
moedas_base_missao = 0;
moedas_bonus_rapidez = 0;
tempo_restante_pct = 0;

bonus_rapidez_atual = function(_m) {
    var _base = moedas_da_missao(_m);
    var _frac = clamp(tempo_restante_missao / max(1, tempo_total_missao), 0, 1);
    return round(_base * _frac * bonus_velocidade_max / 5) * 5;
};

// =====================================================================
// DECORACAO DA COZINHA PELA PERSONALIDADE DO MENTOR
// 0 CHEF: classica e rustica (panelas de cobre, tapete xadrez)
// 1 GENNARO: italiano (bandeirinhas, alho, pimentas, tapete tricolor)
// 2 HIRO: oriental e zen (lanternas, petalas, tatame)
// 3 SOFIA: elegante (lustres, detalhes dourados, tapete real)
// Tudo e so visual: nao tem colisao. Troca com fade ao subir de nivel.
// =====================================================================
decor_nivel = min(mentor_nivel, 3);
decor_alpha = 1;

desenhar_decoracao = function(_nivel, _a) {
    if (_a <= 0) return;
    var t = current_time;
    // area livre do piso, no centro (entre as estacoes de cima e a bancada)
    var rx1 = 400, ry1 = 330, rx2 = 880, ry2 = 515;
    var rcx = (rx1 + rx2) / 2, rcy = (ry1 + ry2) / 2;
    var ouro = make_color_rgb(226, 180, 80);

    switch (_nivel) {
        case 0: // ---------------- CHEF: classico ----------------
            draw_set_alpha(_a);
            draw_set_color(make_color_rgb(176, 62, 52));
            draw_rectangle(rx1, ry1, rx2, ry2, false);
            draw_set_alpha(_a * 0.55);
            draw_set_color(make_color_rgb(250, 240, 222));
            for (var xx = rx1 + 12; xx < rx2 - 12; xx += 48) draw_rectangle(xx, ry1, xx + 24, ry2, false);
            for (var yy = ry1 + 12; yy < ry2 - 12; yy += 48) draw_rectangle(rx1, yy, rx2, yy + 24, false);
            draw_set_alpha(_a);
            draw_set_color(make_color_rgb(86, 52, 36));
            draw_rectangle(rx1, ry1, rx2, ry2, true);
            draw_rectangle(rx1 + 1, ry1 + 1, rx2 - 1, ry2 - 1, true);
            // trilhos com panelas de cobre penduradas
            var trilhos = [[235, 435], [845, 1040]];
            for (var g = 0; g < 2; g++) {
                draw_set_color(make_color_rgb(92, 64, 44));
                draw_line_width(trilhos[g][0], 178, trilhos[g][1], 178, 3);
                for (var px = trilhos[g][0] + 15; px <= trilhos[g][1] - 10; px += 50) {
                    draw_set_color(make_color_rgb(110, 110, 110));
                    draw_line_width(px, 178, px, 194, 2);
                    draw_set_color(make_color_rgb(184, 115, 51));
                    draw_circle(px, 206, 13, false);
                    draw_set_color(make_color_rgb(140, 84, 38));
                    draw_circle(px, 206, 9, false);
                    draw_set_color(make_color_rgb(222, 160, 90));
                    draw_circle(px - 4, 202, 3, false);
                }
            }
            break;

        case 1: // ---------------- GENNARO: italiano ----------------
            // tapete tricolor
            var wb = (rx2 - rx1) / 3;
            draw_set_alpha(_a);
            draw_set_color(make_color_rgb(0, 146, 70));
            draw_rectangle(rx1, ry1, rx1 + wb, ry2, false);
            draw_set_color(make_color_rgb(244, 244, 240));
            draw_rectangle(rx1 + wb, ry1, rx1 + 2 * wb, ry2, false);
            draw_set_color(make_color_rgb(206, 43, 55));
            draw_rectangle(rx1 + 2 * wb, ry1, rx2, ry2, false);
            draw_set_color(make_color_rgb(70, 46, 34));
            draw_rectangle(rx1, ry1, rx2, ry2, true);
            draw_rectangle(rx1 + 1, ry1 + 1, rx2 - 1, ry2 - 1, true);
            // bandeirinhas verde, branco e vermelho ao longo da parede
            var cores_it = [make_color_rgb(0, 146, 70), make_color_rgb(244, 244, 240), make_color_rgb(206, 43, 55)];
            draw_set_color(make_color_rgb(70, 46, 34));
            draw_line_width(31, 173, 1249, 173, 2);
            for (var i = 0; 40 + i * 38 < 1230; i++) {
                var bx = 40 + i * 38;
                draw_set_color(cores_it[i mod 3]);
                draw_triangle(bx, 174, bx + 30, 174, bx + 15, 196, false);
            }
            // trança de alho (esquerda) e fio de pimentas (direita)
            draw_set_color(make_color_rgb(110, 90, 60));
            draw_line_width(330, 172, 330, 236, 2);
            for (var k = 0; k < 5; k++) {
                draw_set_color(make_color_rgb(245, 240, 225));
                draw_circle(330 + (k mod 2) * 6 - 3, 188 + k * 11, 6, false);
                draw_set_color(make_color_rgb(205, 195, 170));
                draw_circle(330 + (k mod 2) * 6 - 3, 186 + k * 11, 2, false);
            }
            draw_set_color(make_color_rgb(110, 90, 60));
            draw_line_width(950, 172, 950, 236, 2);
            for (var k2 = 0; k2 < 5; k2++) {
                draw_set_color(make_color_rgb(200, 40, 30));
                draw_ellipse(950 + (k2 mod 2) * 8 - 8, 190 + k2 * 11, 950 + (k2 mod 2) * 8 - 1, 204 + k2 * 11, false);
            }
            break;

        case 2: // ---------------- HIRO: oriental / zen ----------------
            // tatame: duas esteiras
            draw_set_alpha(_a);
            draw_set_color(make_color_rgb(190, 198, 128));
            draw_rectangle(rx1, ry1, rcx - 2, ry2, false);
            draw_rectangle(rcx + 2, ry1, rx2, ry2, false);
            draw_set_alpha(_a * 0.25);
            draw_set_color(make_color_rgb(120, 130, 70));
            for (var wy = ry1 + 6; wy < ry2; wy += 9) {
                draw_line(rx1, wy, rcx - 2, wy);
                draw_line(rcx + 2, wy, rx2, wy);
            }
            draw_set_alpha(_a);
            draw_set_color(make_color_rgb(70, 84, 52));
            for (var b = 0; b < 3; b++) {
                draw_rectangle(rx1 + b, ry1 + b, rcx - 2 - b, ry2 - b, true);
                draw_rectangle(rcx + 2 + b, ry1 + b, rx2 - b, ry2 - b, true);
            }
            // lanternas de papel balancando
            var lan = [260, 330, 400, 870, 940, 1010];
            for (var L = 0; L < array_length(lan); L++) {
                var lx = lan[L];
                var off = sin(t / 650 + L * 1.3) * 3;
                draw_set_color(make_color_rgb(90, 60, 40));
                draw_line_width(lx, 172, lx + off, 196, 2);
                draw_set_color(make_color_rgb(200, 50, 45));
                draw_ellipse(lx + off - 14, 196, lx + off + 14, 228, false);
                draw_set_color(make_color_rgb(150, 30, 30));
                draw_line(lx + off - 7, 198, lx + off - 7, 226);
                draw_line(lx + off + 7, 198, lx + off + 7, 226);
                draw_line(lx + off, 196, lx + off, 228);
                draw_set_color(make_color_rgb(60, 40, 30));
                draw_rectangle(lx + off - 8, 193, lx + off + 8, 197, false);
                draw_rectangle(lx + off - 8, 227, lx + off + 8, 231, false);
                draw_set_color(ouro);
                draw_line_width(lx + off, 231, lx + off, 244, 2);
            }
            // petalas de cerejeira flutuando
            for (var p = 0; p < 10; p++) {
                var px2 = 240 + ((p * 149 + t * 0.015 * (1 + (p mod 3))) mod 800);
                var py2 = 215 + ((p * 83 + t * 0.02) mod 330);
                draw_set_alpha(_a * 0.8);
                draw_set_color(make_color_rgb(250, 178, 196));
                draw_ellipse(px2 - 4, py2 - 2.5, px2 + 4, py2 + 2.5, false);
            }
            break;

        case 3: // ---------------- SOFIA: elegante ----------------
            // tapete vinho com borda dourada e losango central
            draw_set_alpha(_a);
            draw_set_color(make_color_rgb(96, 30, 56));
            draw_rectangle(rx1, ry1, rx2, ry2, false);
            draw_set_color(ouro);
            draw_rectangle(rx1 + 6, ry1 + 6, rx2 - 6, ry2 - 6, true);
            draw_rectangle(rx1 + 10, ry1 + 10, rx2 - 10, ry2 - 10, true);
            for (var d = 0; d < 2; d++) {
                var sx = 110 - d * 45, sy = 62 - d * 26;
                draw_line_width(rcx, rcy - sy, rcx + sx, rcy, 2);
                draw_line_width(rcx + sx, rcy, rcx, rcy + sy, 2);
                draw_line_width(rcx, rcy + sy, rcx - sx, rcy, 2);
                draw_line_width(rcx - sx, rcy, rcx, rcy - sy, 2);
            }
            draw_circle(rx1 + 24, ry1 + 24, 4, false);
            draw_circle(rx2 - 24, ry1 + 24, 4, false);
            draw_circle(rx1 + 24, ry2 - 24, 4, false);
            draw_circle(rx2 - 24, ry2 - 24, 4, false);
            for (var fx = rx1 + 4; fx < rx2; fx += 8) {
                draw_line(fx, ry1, fx, ry1 - 6);
                draw_line(fx, ry2, fx, ry2 + 6);
            }
            // friso dourado na parede e lustres de cristal
            draw_line_width(31, 174, 1249, 174, 3);
            var lus = [330, 640, 950];
            for (var s = 0; s < array_length(lus); s++) {
                var sx2 = lus[s];
                draw_set_alpha(_a * 0.12);
                draw_set_color(make_color_rgb(255, 230, 150));
                draw_circle(sx2, 204, 34, false);
                draw_set_alpha(_a);
                draw_set_color(ouro);
                draw_line_width(sx2, 174, sx2, 190, 2);
                draw_rectangle(sx2 - 22, 190, sx2 + 22, 194, false);
                for (var cr = -1; cr <= 1; cr++) {
                    var cxp = sx2 + cr * 16;
                    draw_set_color(ouro);
                    draw_line(cxp, 194, cxp, 206);
                    draw_set_alpha(_a * (0.7 + 0.3 * sin(t / 300 + sx2 + cr)));
                    draw_set_color(make_color_rgb(190, 225, 255));
                    draw_triangle(cxp - 4, 206, cxp + 4, 206, cxp, 200, false);
                    draw_triangle(cxp - 4, 206, cxp + 4, 206, cxp, 214, false);
                    draw_set_alpha(_a);
                }
            }
            break;
    }
    draw_set_alpha(1);
    draw_set_color(c_white);
};
