/// THE COMPUTER'S SNAKE in the HISS-MAS GAMES: Ari, Peto's bad eldest cousin, for who has nobody to play with. This is what every
/// game needs for that: his looks, the page that asks who the rival is, and how good he is. How he plays is in a script of each
/// game's own (scr_xmas_snow_cpu, the snowball duel; scr_xmas_race_cpu, the snowboard race; scr_xmas_skate_cpu, the skating;
/// scr_xmas_hockey_cpu, the hockey match; scr_xmas_word_cpu, the word contest; scr_xmas_gods_cpu, the temple heist).
///
/// He is player 2, and a snake like the others (obj_game.xmas.snakes[ARI]), with the same keys: a game only has to ask him for them
/// instead of a player. So he can't do anything a player can't. Better only means: quicker, and with fewer mistakes.
///
/// To let him play another game: put cpu: true on its card (xmas_events), make a struct of it that gives him his keys in its
/// controls (see HissSnowCpu), and start that one if obj_game.xmas.cpu is above 0.
#macro ARI 2                    // his place in obj_game.xmas.snakes, after Peto and Sockee

/// Sets him up, once (obj_game, from xmas_games_setup).
function xmas_cpu_setup()
{
    xmas.cpu = 0;               // the game that plays now: 0 for two players, or how good Ari is (1 to 3)
    xmas.rival = 2;             // the page that asks for the rival: its line (0: a friend, 1 to 3: Ari)...
    xmas.rival_ask = false;     // ... true while it's there, over the cards...
    xmas.rival_level = 0;       // ... and the level that was chosen before it
    xmas.cpu_won = [0, 0];      // games won against him, and by him, since the game was opened
    xmas.snakes[ARI] =
    {
        name: "ARI", nice: "Ari", kind: "Peto's bad eldest cousin",
        head: spr_xmas_ari, bare_head: spr_xmas_aribare, ball: spr_xmas_ariball, body: spr_xmas_aribody, tail: spr_xmas_aritail, hat: spr_xmas_arihat,
        colour: make_colour_rgb(206, 140, 255),
    };
}

/// True while the computer plays player 2.
function xmas_cpu_on() { return obj_game.xmas.cpu > 0; }

/// The snake of player 2, if player 1 has snake _first.
function xmas_second_snake(_first) { return xmas_cpu_on() ? ARI : 1 - _first; }

/// The score against him, for the results.
function xmas_cpu_score() { return "YOU " + string(obj_game.xmas.cpu_won[0]) + " - " + string(obj_game.xmas.cpu_won[1]) + " ARI"; }

/// The lines of the page that asks who the rival is. (Alone on a phone the first, a friend, isn't there.)
function xmas_rival_items() { return ["A FRIEND, ON THIS PC", "ARI: EASY", "ARI: NORMAL", "ARI: HARD"]; }

/// One step of that page (obj_game). _card: the game's (see xmas_events).
function xmas_rival_step(_menu, _card)
{
    var _n = array_length(xmas_rival_items());
    if (xmas_alone()) xmas.rival = max(1, xmas.rival);
    if (_menu.back) { xmas.rival_ask = false; play_sfx(sfx.select); }
    else if (_menu.up || _menu.down) { xmas.rival = (xmas.rival + (_menu.down ? 1 : _n - 1)) mod _n; if (xmas_alone() && xmas.rival == 0) xmas.rival = _menu.down ? 1 : _n - 1; xmas.note_t = 0; play_sfx(sfx.select); }
    else if (_menu.ok)
    {
        // (He needs no controller.)
        if (xmas.rival == 0 && xmas_pad_missing(1)) { xmas.note_t = 150; play_sfx(sfx.wrong); return; }
        xmas.rival_ask = false;
        xmas.cpu = xmas.rival;
        xmas_sfx("jingle");
        _card.start(xmas.rival_level);
    }
}

/// Draws it over the cards (640 x 360). _name: the game's.
function xmas_rival_draw(_name)
{
    static _about =
    [
        "Two players, side by side.",
        "He is half asleep, and it shows.",
        "He plays to win, and he lets you know it.",
        "He hasn't lost since the last ice age.",
    ];
    var _g = obj_game, _gold = make_colour_rgb(255, 230, 120), _hint = make_colour_rgb(190, 210, 255), _it = _g.xmas.snakes[ARI], _on = _g.xmas.rival > 0;
    draw_set_colour(c_black);
    draw_set_alpha(0.6);
    draw_rectangle(0, 0, 640, 360, false);
    draw_set_alpha(1);
    draw_set_colour(_it.colour);
    draw_roundrect_ext(77, 57, 563, 303, 20, 20, false);
    draw_set_colour(make_colour_rgb(30, 24, 70));
    draw_roundrect_ext(80, 60, 560, 300, 18, 18, false);
    draw_set_colour(c_white);
    hud_text(320, 70, _name, 0.34, fa_center, _hint);
    xmas_rainbow_text(320, 86, xmas_alone() ? "HOW GOOD IS ARI?" : "WHO IS YOUR RIVAL?", 0.62);
    if (xmas_alone()) menu_list(236, 141, ["EASY", "NORMAL", "HARD"], _g.xmas.rival - 1, 27, 0.44);
    else menu_list(236, 128, xmas_rival_items(), _g.xmas.rival, 27, 0.44);
    // He waits at the right, and laughs when he's chosen; or a friend does, the other snake.
    var _who = _on ? ARI : 1 - xmas_first_snake(), _sn = _g.xmas.snakes[_who], _f = _g.frame, _hop = _on ? abs(sin(_f * 0.12)) * 5 : 0;
    draw_sprite_ext(_sn.head, _on ? ((_f mod 50 < 25) ? 2 : 0) : ((_f mod 150 < 10) ? 1 : 0), 462, 174 - _hop, -1.9, 1.9, 0, c_white, 1);
    hud_text(462, 217, _sn.name, 0.46, fa_center, _sn.colour);
    if (_on) body_text(462, 236, "Peto's bad eldest cousin", c_white, fa_center);
    if (_g.xmas.cpu_won[0] + _g.xmas.cpu_won[1] > 0) hud_text(236, 237, xmas_cpu_score(), 0.3, fa_center, _gold);
    var _red = (_g.xmas.note_t > 0 && (_g.frame div 8) mod 2 == 0) ? c_white : make_colour_rgb(255, 170, 120);
    if (!_on && xmas_pad_missing(1)) body_text(320, 256, "Player 2's controller isn't plugged in.", _red, fa_center);
    else body_text(320, 256, _about[_g.xmas.rival], _gold, fa_center);
    body_text(320, 278, touch_hint("Up / Down: choose    " + xmas_hint_key("Enter", "A") + ": play    " + xmas_hint_key("Esc", "B") + ": back to the cards"), _hint, fa_center);
}

/// On the pages that show how a game is played: he looks on from player 2's side (640 x 360).
function xmas_cpu_draw_side()
{
    var _sn = obj_game.xmas.snakes[ARI], _f = obj_game.frame;
    hud_text(577, 50, "YOUR RIVAL", 0.3, fa_center, _sn.colour);
    hud_text(577, 64, _sn.name, 0.32, fa_center, _sn.colour);
    draw_sprite_ext(_sn.head, (_f mod 170 < 40 && _f mod 10 < 5) ? 2 : ((_f mod 110 > 102) ? 1 : 0), 577, 136 + sin(_f * 0.06) * 3, -1.5, 1.5, 0, c_white, 1);
    body_text(577, 178, "Peto's bad", c_white, fa_center);
    body_text(577, 192, "eldest cousin", c_white, fa_center);
}
