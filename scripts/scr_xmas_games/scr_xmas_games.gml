/// HISS-MAS GAMES: the Christmas mini-games, where the two snakes play against each other. This is
/// their menus: the page "xmas_pick" (WHERE TO? Winter Wonderland or the Hiss-mas Games) and "xmas_games"
/// (a card for each event). The pages before them, and their order, are in scr_xmas (xmas_page). Online they
/// show in the room, for both players, and the host chooses (see scr_xmas_net).
///
/// To add an event: put its card in xmas_events(), with a start() that begins it, a card() that draws its
/// picture and its room, the XROOM_... that begins it online (without one it's only for one PC). An event plays in a
/// state of obj_game's own, with a line in its Step and one in its Draw GUI (see "xrace", the snowboard race in
/// scr_xmas_race, "xword", the word contest in scr_xmas_word, "xsnow", the snowball duel in scr_xmas_snow,
/// "xgods", the temple heist in scr_xmas_gods, and "xskate", the ice-skating races in scr_xmas_skate, with the secret hockey match of scr_xmas_hockey). It is a struct made from HissEvent, below. At its end it calls xmas_games_won.
/// Before it starts it can show how it's played: see scr_xmas_howto. With cpu: true on its card, Enter first asks who the
/// rival is, a friend or the computer: see scr_xmas_cpu.

/// The events, in the order of their cards. One without start() isn't ready: its card is a wrapped present.
function xmas_events()
{
    static _all =
    [
        {
            name: "DOWNHILL HISS", kind: "Snowboard race", tests: "SPEED",
            about: "First down the mountain wins! Go through the red flags, and do tricks off the ramps, to get faster.",
            room: XROOM_RACE,
            cpu: true,
            start: function() { xmas_race_start(true); },
            keys: function(_ks)
            {
                // (On a controller the left stick always works too.)
                var _st = set_uses_pad(_ks) ? "Stick / " : "";
                return ["Turn: " + _st + act_text(_ks, "left") + ", " + act_text(_ks, "right") + "    Tuck (faster): " + ((touch_on() && _ks == "p1") ? "JUMP + swipe right, hold" : _st + act_text(_ks, "down")),
                        "Jump, and a trick in the air: " + act_text(_ks, "jump"),
                        "Brake, and throw snow behind you: " + act_text(_ks, "parry"),
                        "Use your present: " + act_text(_ks, "tongue")];
            },
            card: function(_m, _on, _c)
            {
                var _first = xmas_first_snake();
                draw_sprite_ext(spr_xmas_pine, 0, _m - 42, 148, 0.5, 0.5, 0, _c, 1);
                draw_sprite_ext(spr_xmas_pine, 0, _m + 42, 146, 0.5, 0.5, 0, _c, 1);
                xmas_draw_boarder(1 - _first, _m + 26, 168, 24, 1, 0, 0.8);
                xmas_draw_boarder(_first, _m - 12, 180, 24, 1, _on ? 2 : 0, 0.9);
            },
        },
        {
            name: "LETTER HISS-TERIA", kind: "Word contest", tests: "WITS",
            about: "You're both after the same hidden word: first to fill it wins! Snatch the letters your rival needs.",
            levels: 5,      // (keys 1 to 5 on the cards' page start with that one)
            room: XROOM_WORD,
            start: function(_level = 0) { xmas_word_start(_level); },
            keys: function(_ks)
            {
                var _st = set_uses_pad(_ks) ? "Stick / " : "";
                return ["Move: " + _st + act_text(_ks, "left") + ", " + act_text(_ks, "right") + "    Jump: " + act_text(_ks, "jump"),
                        "Tongue (letters, bees, mushrooms): " + act_text(_ks, "tongue"),
                        "Stuck in Mango's snow-honey? Tap " + act_text(_ks, "jump")];
            },
            card: function(_m, _on, _c)
            {
                var _first = xmas_first_snake();
                for (var _k = -2; _k < 2; _k++) draw_sprite_ext(spr_xmas_brick, 0, _m + _k * 24, 176, 0.75, 0.75, 0, _c, 1);
                for (var _k = 0; _k < 2; _k++) draw_sprite_ext(obj_game.xmas.snakes[(_k == 0) ? _first : 1 - _first].head, _on ? 2 : 0, _m + (_k * 2 - 1) * 30, 166, 1 - _k * 2, 1, 0, _c, 1);
                for (var _k = 0; _k < 3; _k++)
                {
                    var _y = 128 - ((_k == 1) ? 12 : 0) + (_on ? sin(obj_game.frame * 0.1 + _k) * 3 : 0);
                    draw_sprite_ext(spr_orb, 0, _m + (_k - 1) * 32, _y, 0.8, 0.8, 0, _c, 1);
                    hud_text(_m + (_k - 1) * 32, _y - 9, string_char_at("ABC", _k + 1), 0.44, fa_center, _c);
                }
            },
        },
        {
            name: "BEST SERVED COLD", kind: "Snowball duel", tests: "ACCURACY",
            about: "Serve snowballs over the net into the basket behind your rival. A full one brings the snow down on them!",
            room: XROOM_SNOW,
            cpu: true,
            start: function() { xmas_snow_start(true); },
            keys: function(_ks)
            {
                var _st = set_uses_pad(_ks) ? "Stick / " : "", _l = act_text(_ks, "left"), _r = act_text(_ks, "right");
                return ["Move: " + _st + _l + ", " + _r + "    Jump: " + act_text(_ks, "jump") + ", hold: higher",
                        "On the ground, toss a snowball: hold " + act_text(_ks, "tongue") + "    Hit it: let go",
                        "Later is harder. Aim meanwhile: " + _st + _l + ", " + _r,
                        "Parry a snowball: " + act_text(_ks, "parry")];
            },
            card: function(_m, _on, _c)
            {
                var _first = xmas_first_snake(), _t = _on ? obj_game.frame : 0;
                draw_sprite_ext(spr_xmas_heap, 0, _m - 38, 190, 0.3, 0.2, 0, _c, 1);
                draw_sprite_ext(spr_xmas_heap, 0, _m + 38, 190, 0.3, 0.2, 0, _c, 1);
                draw_set_colour(_c);
                for (var _k = 0; _k <= 2; _k++) draw_line_width(_m - 4 + _k * 4, 140 + _k * 3, _m - 4 + _k * 4, 184 + _k * 3, 1.2);
                for (var _k = 0; _k <= 8; _k++) draw_line_width(_m - 4, 140 + _k * 5.5, _m + 4, 146 + _k * 5.5, (_k == 0) ? 3 : 1.2);
                draw_set_colour(c_white);
                for (var _k = 0; _k < 2; _k++) draw_sprite_ext(obj_game.xmas.snakes[(_k == 0) ? _first : 1 - _first].head, _on ? 2 : 0, _m + (_k * 2 - 1) * 36, 172, 1 - _k * 2, 1, 0, _c, 1);
                // A snowball goes over the net, and back.
                var _q = 0.5 - 0.5 * cos(_t * 0.05);
                if (!_on) _q = 0.35;
                draw_sprite_ext(spr_xmas_snowball, 0, _m - 34 + 68 * _q, 156 - dsin(180 * _q) * 38, 0.75, 0.75, _t * 6, _c, 1);
            },
        },
        {
            name: "GODS REST YE MERRY", kind: "Temple heist", tests: "PERSEVERANCE",
            room: XROOM_GODS,
            about: "Gods sleep on a turning column. Tongue the gem of one that sleeps, and carry the diamond home to your tree!",
            start: function() { xmas_gods_start(true); },
            keys: function(_ks)
            {
                var _st = set_uses_pad(_ks) ? "Stick / " : "";
                return ["Move: " + _st + act_text(_ks, "left") + ", " + act_text(_ks, "right") + "    Jump: " + act_text(_ks, "jump"),
                        "Drop through a platform: " + act_text(_ks, "down") + " + " + act_text(_ks, "jump"),
                        "Tongue (gems, diamonds, treats): " + act_text(_ks, "tongue"),
                        "Parry magic, and send it to your rival: " + act_text(_ks, "parry")];
            },
            card: function(_m, _on, _c)
            {
                var _first = xmas_first_snake(), _t = _on ? obj_game.frame : 0, _y = 158 + sin(_t * 0.03) * 7;
                draw_sprite_part_ext(spr_xmas_godpillar, 0, 0, 0, 84, 64, _m - 16.8, 108, 0.4, 0.4, _c, 1);
                draw_sprite_part_ext(spr_xmas_godpillar, 0, 0, 0, 84, 64, _m - 16.8, 133.6, 0.4, 0.4, _c, 1);
                draw_sprite_part_ext(spr_xmas_godpillar, 0, 0, 0, 84, 64, _m - 16.8, 159.2, 0.4, 0.4, _c, 1);
                xmas_draw_god(1, 2, _m - 21, _y, -90, 0.42, _c);
                xmas_draw_god(3, 0, _m + 21, _y, 90, 0.42, _c);
                xmas_draw_god(0, (_t mod 240 < 150) ? 0 : 2, _m, _y, 0, 0.45, _c);
                for (var _k = 0; _k < 2; _k++) draw_sprite_ext(obj_game.xmas.snakes[(_k == 0) ? _first : 1 - _first].head, _on ? 2 : 0, _m + (_k * 2 - 1) * 40, 184, 0.75 - _k * 1.5, 0.75, 0, _c, 1);
                draw_sprite_ext(spr_xmas_diamond, 0, _m + 45, 156 - abs(sin(_t * 0.07)) * 8, 0.6, 0.6, 0, merge_colour(c_black, xmas_god_colour(3), _on ? 1 : 0.6), 1);
            },
        },
        {
            name: xmas_skate_card(), kind: "Ice skating", tests: "CONTROL",
            about: "Three races: mind the snow, the boards, the thin ice and the snowman!",
            levels: 3,      // (the races. The hockey match is a secret: see "The secret game" in scr_xmas_hockey)
            room: XROOM_SKATE,
            cpu: true,
            start: function(_level = 0) { xmas_skate_start(_level); },
            keys: function(_ks)
            {
                var _st = set_uses_pad(_ks) ? "Stick / " : "";
                return ["To the middle: " + _st + act_text(_ks, "left") + "    To the outside: " + _st + act_text(_ks, "right"),
                        "Boost (hold; turns less): " + ((touch_on() && _ks == "p1") ? "JUMP + swipe right" : _st + act_text(_ks, "down")),
                        "Jump, and get out of the snow or the lake: " + act_text(_ks, "jump"),
                        "Grab the snake in front (hold), or take cocoa: " + act_text(_ks, "tongue")];
            },
            card: function(_m, _on, _c)
            {
                // The rink, and the snakes on their way round the snowman.
                var _first = xmas_first_snake(), _t = _on ? obj_game.frame * 2.4 : 40;
                draw_set_colour(merge_colour(c_black, make_colour_rgb(134, 176, 236), _on ? 1 : 0.65));
                draw_ellipse(_m - 52, 146, _m + 52, 194, false);
                draw_set_colour(merge_colour(c_black, c_white, _on ? 1 : 0.65));
                draw_ellipse(_m - 24, 160, _m + 24, 178, false);
                draw_set_colour(c_white);
                for (var _pass = 0; _pass < 2; _pass++)
                {
                    for (var _k = 0; _k < 2; _k++)
                    {
                        var _a = _t + _k * 150, _near = dsin(_a) < 0;
                        if (_near != (_pass == 1)) continue;
                        var _s = _near ? 0.8 : 0.62;
                        draw_sprite_ext(obj_game.xmas.snakes[(_k == 0) ? _first : 1 - _first].head, _on ? 2 : 0, _m + dcos(_a) * 38, 166 - dsin(_a) * 15, _near ? _s : -_s, _s, 0, _c, 1);
                    }
                    if (_pass == 0) draw_sprite_ext(spr_xmas_snowman, 0, _m, 174, 0.6, 0.6, 0, _c, 1);
                }
            },
        },
    ];
    return _all;
}

/// Sets the games up, once (obj_game, from xmas_setup).
function xmas_games_setup()
{
    xmas.game_pick = 0;         // the page "xmas_pick": 0 Winter Wonderland, 1 the Hiss-mas Games
    xmas.event = 0;             // the page "xmas_games": the card
    xmas.note_t = 0;            // steps left of "not ready yet"
    xmas.medals = [0, 0];       // events won by Peto and by Sockee since the game was opened
    xmas.race = undefined;
    xmas.contest = undefined;
    xmas.duel = undefined;
    xmas.heist = undefined;
    xmas.skate = undefined;
    xmas.skate_learnt = [];     // the rinks whose pages have been shown since its card
    xmas.contest_last = "";     // the word contest's last word
    xmas.word_won = [];         // the levels of the word contest won since it was started: { at, who }
    xmas_cpu_setup();
}

/// The tune of the event that plays now, by obj_game's state ("" if there is none).
function xmas_event_tune()
{
    switch (obj_game.state)
    {
        case "xrace": return "mus_xmas_race.ogg";
        case "xword": return "mus_xmas_word.ogg";
        case "xgods": return "mus_xmas_gods.ogg";
        case "xsnow":
        case "xskate": return "mus_xmas_ice.ogg";       // (the snowball duel, the skating races and the hockey match)
    }
    return "";
}

/// Plays the event's tune, at speed _pitch (1: as it is; xmas_games_back sets it back).
function xmas_games_music(_pitch = 1)
{
    with (obj_game)
    {
        play_music(xmas_tune(xmas_event_tune()));
        if (music_id == -1) return;
        audio_sound_gain(music_id, music_gain(), 0);
        audio_sound_pitch(music_id, _pitch);
    }
}

/// One step of event _ev (a HissEvent): playing, paused or on its results. _pause: P, Esc or Start was
/// pressed; _again(): starts another go; _free(): frees it, on the way back to the cards.
function xmas_event_step(_ev, _menu, _pause, _again, _free)
{
    if (xmas_howto_step(_ev, _menu)) return;
    var _quit = false;
    var _unplugged = xmas_pad_missing(0) || xmas_pad_missing(1);    // (the event waits for the controller)
    if (_ev.paused)
    {
        if (keyboard_check_pressed(ord("Q")) || touch_key("quit") || any_pad_pressed(gp_select)) _quit = true;
        else if ((_pause || _menu.ok) && !_unplugged) { _ev.paused = false; audio_resume_all(); }
    }
    else if (_ev.phase == "over")
    {
        _ev.over_t++;
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_ev.over_t > 70)
        {
            if (_menu.back) _quit = true;
            else if (_menu.ok) { obj_game.play_sfx(obj_game.sfx.select); _again(); return; }
        }
        _ev.after();
    }
    else if (_pause || _unplugged) { _ev.paused = true; audio_pause_all(); }
    else _ev.step();
    if (!_quit) return;
    audio_resume_all();
    _free();
    xmas_games_back();
}

/// What every event has: its phases, the snow and sparks that fly about, the pause and the results.
/// An event adds step() and draw().
function HissEvent() constructor
{
    phase = "ready";            // ready (3, 2, 1) | go | over (the results)
    t = 0;                      // steps in this phase
    over_t = 0;
    paused = false;
    winner = -1;                // the player (0 or 1) who won; 2: a dead heat
    howto = undefined;          // the pages it shows before it starts (a HissHowTo), until they have been read
    bits = [];                  // snow and sparks flying: { x, y, vx, vy, life, full, size, col }

    /// Snow (or sparks) flies up at (_x, _y).
    static puff = function(_x, _y, _n, _col = c_white, _force = 2.4)
    {
        repeat (_n)
        {
            if (array_length(bits) > 260) return;
            var _d = random(360), _f = random_range(0.3, 1) * _force, _l = irandom_range(16, 34);
            array_push(bits, { x: _x, y: _y, vx: lengthdir_x(_f, _d), vy: lengthdir_y(_f, _d) - 1, life: _l, full: _l, size: random_range(1.5, 4), col: _col });
        }
    };

    static move_bits = function()
    {
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _b = bits[_i];
            _b.x += _b.vx;
            _b.y += _b.vy;
            _b.vy += 0.08;
            if (--_b.life <= 0) array_delete(bits, _i, 1);
        }
    };

    /// One step while the results are shown.
    static after = function() { move_bits(); };

    /// What player _pid is called on the screen.
    static label = function(_pid) { return "P" + string(_pid + 1); };

    /// Online: how many steps ago the other PC sent what comes in now. (Each game online has its own.)
    static late = function() { return 0; };

    static sound = function(_name) { obj_game.play_sfx(obj_game.sfx[$ _name]); };

    /// GET READY, 3, 2, 1 (180 steps), in the middle of the screen.
    static draw_ready = function()
    {
        if (t < 30) hud_text(320, 170, "GET READY!", 0.8, fa_center);
        else hud_text(320, 156, string(3 - (t - 30) div 50), 1.8 - ((t - 30) mod 50) * 0.014, fa_center, make_colour_rgb(255, 230, 120));
    };

    static draw_paused = function()
    {
        draw_set_colour(c_black);
        draw_set_alpha(0.5);
        draw_rectangle(0, 0, 640, 360, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        hud_text(320, 150, "PAUSED", 0.9, fa_center);
        body_text(320, 200, xmas_hint_key("P", "Start") + ": carry on    " + xmas_hint_key("Q", "Back") + ": back to the Hiss-mas Games", c_white, fa_center);
        for (var _i = 0; _i < 2; _i++) if (xmas_pad_missing(_i)) body_text(320, 222 + _i * 16, "Player " + string(_i + 1) + "'s controller is unplugged: plug it in to carry on.", make_colour_rgb(255, 170, 120), fa_center);
    };

    /// The results, like the end of Winter Wonderland: _title, _score (or the cup so far), and what to press (_back:
    /// Esc goes back to the cards). False while they still fade in (then the event draws nothing more).
    static draw_results = function(_title, _again, _score = undefined, _back = true)
    {
        var _in = min(1, over_t / 20), _md = obj_game.xmas.medals;
        draw_set_colour(make_colour_rgb(20, 10, 50));
        draw_set_alpha(0.65 * _in);
        draw_rectangle(0, 0, 640, 360, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        if (_in < 1) return false;
        for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
        xmas_rainbow_text(320, 50, _title, 1);
        hud_text(320, 266, _score ?? ("PETO " + string(_md[0]) + " - " + string(_md[1]) + " SOCKEE"), 0.45, fa_center, make_colour_rgb(255, 230, 120));
        if (over_t > 70) draw_results_keys(_again, _back);
        return true;
    };

    static draw_results_keys = function(_again, _back)
    {
        if ((obj_game.frame div 25) mod 2 == 0) hud_text(320, 296, xmas_hint_key("ENTER", "A") + ": " + _again, 0.42, fa_center);
        if (_back) body_text(320, 324, xmas_hint_key("Esc", "B") + ": back to the Hiss-mas Games", make_colour_rgb(190, 210, 255), fa_center);
    };

    /// Player _pid with snake _who on the results: how it did is _text; _sad: it makes a face.
    static draw_result = function(_pid, _who, _won, _sad, _text)
    {
        var _sn = obj_game.xmas.snakes[_who], _w = obj_game.frame * 0.09;
        var _x = 210 + _pid * 220, _f = (_pid == 0) ? 1 : -1, _s = _won ? 2.2 : 1.6;
        draw_sprite_ext(_sn.head, _won ? 2 : (_sad ? 3 : 0), _x, 178 - (_won ? abs(sin(_w)) * 14 : 0), _f * _s, _s, _won ? sin(_w) * 7 : 0, c_white, 1);
        if (_won) draw_sprite_ext(spr_xmas_cup, 0, _x - _f * 80, 206, 1, 1, 0, c_white, 1);
        hud_text(_x, 214, label(_pid) + " " + _sn.name, 0.5, fa_center, _sn.colour);
        hud_text(_x, 236, _text, 0.42, fa_center, _won ? make_colour_rgb(255, 230, 120) : c_white);
    };
}

/// Snake _who (0 Peto, 1 Sockee) won an event.
function xmas_games_won(_who) { obj_game.xmas.medals[_who]++; }

/// Back to the event cards, from an event.
function xmas_games_back()
{
    with (obj_game)
    {
        xmas.cpu = 0;
        if (music_id != -1) audio_sound_pitch(music_id, 1);
        play_music("mus_xmas.ogg");     // (an event may have had a song of its own)
        menu_go("xmas_games");
    }
}

/// True if player _pid (0 or 1) plays with a controller, but there is none for it. (Online: this PC's player.)
function xmas_pad_missing(_pid)
{
    if (obj_game.net_mode != "") return _pid == obj_game.my_pid && set_uses_pad("p1") && array_length(gamepads_connected()) == 0;
    if (_pid == 1 && xmas_cpu_on()) return false;
    return set_uses_pad(control_set(_pid, 2)) && array_length(player_pads(_pid, 2)) == 0;
}

/// Goes round who plays with what: both on the keyboard, player 2 on a controller, player 1, both.
/// (The same choice as in Options, and saved like it.) Online there is only this PC's player.
function xmas_devices_turn(_step)
{
    var _d = obj_game.settings.devices;
    if (obj_game.net_mode != "")
    {
        _d.p1 = (_d.p1 == "pad") ? "keyboard" : "pad";
        settings_save(obj_game.settings);
        return;
    }
    var _at = ((_d.p2 == "pad") ? 1 : 0) + ((_d.p1 == "pad") ? 2 : 0);
    _at = (_at + _step + 4) mod 4;
    _d.p2 = ((_at & 1) != 0) ? "pad" : "keyboard";
    _d.p1 = ((_at & 2) != 0) ? "pad" : "keyboard";
    settings_save(obj_game.settings);
}

/// Key _key in a hint, with the controller's button for the same if one is plugged in: "Enter / A".
function xmas_hint_key(_key, _button)
{
    return _key + ((array_length(gamepads_connected()) > 0) ? " / " + _button : "");
}

/// The first key (or controller button) for _act in key set _ks: short, for the screen of a game.
function xmas_first_key(_ks, _act)
{
    var _pad = set_uses_pad(_ks), _s = obj_game.settings;
    var _list = _pad ? _s.pads[$ _ks][$ _act] : _s.keys[$ _ks][$ _act];
    for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i] >= 0) return _pad ? pad_name(_list[_i]) : string_replace(string_replace(key_name(_list[_i]), "Left Ctrl", "L Ctrl"), "Right Ctrl", "R Ctrl");
    return "-";
}

/// One step of the pages "xmas_pick" and "xmas_games" (obj_game). Online the host chooses; its friend
/// can change its own controls, and go back.
function xmas_games_menu_step(_menu)
{
    with (obj_game)
    {
        if (xmas.note_t > 0) xmas.note_t--;
        var _online = net_mode != "", _join = xmas_net_joiner();
        if (xmas_page() == "xmas_pick")
        {
            if (_menu.back)
            {
                // To the main menu (online: out of the room).
                if (_online) xmas_room_leave();
                menu_go("main");
                play_music("mus_xmas.ogg");
            }
            else if (_join) return;
            else if (_menu.left || _menu.right) { xmas.game_pick = 1 - xmas.game_pick; play_sfx(sfx.select); }
            else if (_menu.ok)
            {
                if (xmas.game_pick == 1) { xmas_page_go("xmas_games"); return; }
                xmas_sfx("jingle");
                if (_online) xmas_room_play(XROOM_WONDERLAND); else xmas_start();
            }
            return;
        }
        var _all = xmas_events();
        var _n = array_length(_all);
        if (xmas.rival_ask) { xmas_rival_step(_menu, _all[xmas.event]); return; }
        if ((_menu.up || _menu.down) && xmas_alone()) return;
        if (_menu.up || _menu.down) { xmas_devices_turn(_menu.down ? 1 : -1); xmas.note_t = 0; play_sfx(sfx.select); }
        else if (_menu.back) { if (_join) net_event({ t: "xback" }); else xmas_page_go(xmas_alone() ? "xmas_snakes" : "xmas_pick"); }
        else if (_join) return;
        else if (_menu.left || _menu.right) { xmas.event = (xmas.event + (_menu.right ? 1 : _n - 1)) mod _n; xmas.note_t = 0; play_sfx(sfx.select); }
        else
        {
            // Enter plays; so does the number of a level, if the event has levels.
            var _e = _all[xmas.event], _level = _menu.ok ? 0 : -1;
            if (variable_struct_exists(_e, "levels")) for (var _i = 0; _i < _e.levels; _i++) if (keyboard_check_pressed(ord("1") + _i)) _level = _i;
            if (_e.name == xmas_skate_card() && xmas_hockey_key()) _level = xmas_skate_races();
            if (_level < 0) return;
            // (Who is the rival? Player 2's controller only matters after that. The hockey match is only for two players.)
            var _hockey = _e.name == xmas_skate_card() && _level == xmas_skate_races();
            if (!_online && !_hockey && variable_struct_exists(_e, "cpu") && !xmas_pad_missing(0)) { xmas.rival_ask = true; xmas.rival_level = _level; xmas.note_t = 0; play_sfx(sfx.select); return; }
            if (xmas_alone() || !variable_struct_exists(_e, "start") || xmas_pad_missing(0) || xmas_pad_missing(1) || (_online && (!variable_struct_exists(_e, "room") || xmas_room_old(_e.room)))) { xmas.note_t = 150; play_sfx(sfx.wrong); return; }
            xmas_sfx("jingle");
            if (_online) xmas_room_play(_e.room, _level); else _e.start(_level);
        }
    }
}

/// The dark sky and the lights behind the Christmas pages.
function xmas_page_back()
{
    draw_set_colour(make_colour_rgb(20, 10, 50));
    draw_set_alpha(0.6);
    draw_rectangle(0, 0, 640, 360, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
}

/// A card with a snowy floor; the chosen one (_on) has a golden edge.
function xmas_card(_x1, _y1, _x2, _y2, _on, _sky, _floor)
{
    if (_on)
    {
        draw_set_colour(make_colour_rgb(255, 216, 90));
        draw_set_alpha(0.6 + 0.4 * sin(obj_game.frame * 0.12));
        draw_roundrect_ext(_x1 - 4, _y1 - 4, _x2 + 4, _y2 + 4, 20, 20, false);
        draw_set_alpha(1);
    }
    draw_set_colour(_sky);
    draw_roundrect_ext(_x1, _y1, _x2, _y2, 14, 14, false);
    draw_set_colour(make_colour_rgb(226, 238, 252));
    draw_roundrect_ext(_x1, _floor, _x2, _y2, 14, 14, false);
    draw_rectangle(_x1, _floor, _x2 - 1, _floor + 12, false);
    draw_set_colour(c_white);
}

/// Snake _who (0 Peto, 1 Sockee) from above, on its way down the screen: the same head, body and tail
/// as in the levels. Its head is at (_x, _y) and its body lies behind it. _ang: which way it goes (0
/// straight down, more is to the right); _face: the way its head looks (1 right, -1 left); _frame:
/// the head's (0, 1 blinks, 2 mouth open, 3 hurt); _angs: where it went in its last steps, so its body
/// follows in the turns; _gap: from one piece to the next; _nod: how far down its nose points;
/// _up: its tail is swung up over its back (0 to 1); _dig: its tail is in the snow, braking (0 to 1); _fly: its
/// hat streams behind it, at full speed (0 to 1).
function xmas_draw_snake(_who, _x, _y, _ang, _face = 1, _frame = 0, _scale = 1, _angs = undefined, _gap = 9, _nod = 28, _alpha = 1, _up = 0, _dig = 0, _fly = 0)
{
    var _sn = obj_game.xmas.snakes[_who], _t = obj_game.frame;
    var _n = 6, _px = [_x], _py = [_y];
    for (var _k = 1; _k <= _n; _k++)
    {
        var _a = is_undefined(_angs) ? _ang + sin(_k * 1.3) * 14 : _angs[min(_k * 2, array_length(_angs) - 1)];
        _px[_k] = _px[_k - 1] - dsin(_a) * _gap * _scale;
        _py[_k] = _py[_k - 1] - dcos(_a) * _gap * _scale;
    }
    // The back half of it follows the tail: up in the air it comes nearer (bigger) and curls over to
    // one side; in the snow it's stretched out behind.
    var _pieces = array_create(_n + 1);
    for (var _k = 1; _k <= _n; _k++)
    {
        var _w = clamp((_k - 2) / (_n - 2), 0, 1), _s = (1 - _k / (_n + 2) * 0.45) * _scale;
        var _wig = sin(_t * 0.35 + _k * 1.1) * 1.5 * _scale;
        _pieces[_k] =
        {
            x: _px[_k] + _wig - _face * dsin(_w * 110) * 34 * _up * _scale - dsin(_ang) * 12 * _w * _dig * _scale,
            y: _py[_k] - (_w * 20 - _w * _w * 6) * _up * _scale - dcos(_ang) * 12 * _w * _dig * _scale,
            s: (_s + ((_k == _n) ? 0.2 * _scale : 0)) * (1 + 0.75 * _w * _up),
        };
    }
    var _piece = function(_sn, _q, _tail, _alpha) { draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _q.x, _q.y, _q.s, _q.s, 0, c_white, _alpha); };
    var _low = (_up > 0) ? 2 : _n;
    for (var _k = _low; _k >= 1; _k--) _piece(_sn, _pieces[_k], _k == _n, _alpha);
    draw_sprite_ext((_fly > 0) ? _sn.bare_head : _sn.head, _frame, _x, _y - 3 * _scale, _face * _scale, _scale, -_nod * _face, c_white, _alpha);
    if (_fly > 0) xmas_draw_flying_hat(_who, _x, _y - 3 * _scale, _ang, _face, _scale, _nod, _alpha, _fly);
    // (Up in the air, the tail is over all the rest.)
    for (var _k = _low + 1; _k <= _n; _k++) _piece(_sn, _pieces[_k], _k == _n, _alpha);
}

/// The hat of a snake whose head is drawn at (_x, _y), flapping behind it in the wind: the same red or green hat (Ari's is black), but
/// its tip streams up the slope. (The rest as for xmas_draw_snake.)
function xmas_draw_flying_hat(_who, _x, _y, _ang, _face, _scale, _nod, _alpha, _fly)
{
    var _t = obj_game.frame, _ink = make_colour_rgb(42, 26, 48);
    // Where its brim is on the head: as in xmas_hat_sprite, turned and mirrored with it.
    var _r = -_nod * _face, _lx = 1.5 * _face * _scale, _ly = -8.5 * _scale;
    var _bx = _x + _lx * dcos(_r) + _ly * dsin(_r), _by = _y - _lx * dsin(_r) + _ly * dcos(_r) - abs(sin(_t * 0.4)) * 1.5 * _fly;
    // The hat, from the brim to its tip, in waves that get bigger towards the end.
    var _n = 9, _len = lerp(14, 42, _fly) * _scale, _hx = [], _hy = [], _hw = [];
    for (var _i = 0; _i <= _n; _i++)
    {
        var _q = _i / _n, _w = sin(_t * 0.55 - _q * 5) * 7 * _q * _fly * _scale;
        _hx[_i] = _bx - dsin(_ang) * _len * _q + dcos(_ang) * _w;
        _hy[_i] = _by - dcos(_ang) * _len * _q - dsin(_ang) * _w;
        _hw[_i] = lerp(10, 3, _q) * _scale;
    }
    var _light = [make_colour_rgb(255, 90, 90), make_colour_rgb(79, 211, 106), make_colour_rgb(98, 88, 128)][_who], _dark = [make_colour_rgb(184, 20, 44), make_colour_rgb(18, 117, 58), make_colour_rgb(40, 32, 60)][_who];
    var _fur = (_who == ARI) ? make_colour_rgb(150, 144, 174) : make_colour_rgb(240, 247, 255);
    draw_set_alpha(_alpha);
    for (var _l = 0; _l < 2; _l++)
    {
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i <= _n; _i++)
        {
            var _w = _hw[_i] + ((_l == 0) ? 1.6 * _scale : 0);
            draw_vertex_colour(_hx[_i] - dcos(_ang) * _w, _hy[_i] + dsin(_ang) * _w, (_l == 0) ? _ink : _light, _alpha);
            draw_vertex_colour(_hx[_i] + dcos(_ang) * _w, _hy[_i] - dsin(_ang) * _w, (_l == 0) ? _ink : _dark, _alpha);
        }
        draw_primitive_end();
    }
    // Its bobble, and the brim.
    var _turn = _face * (8 - _nod), _ex = dcos(_turn) * 9.5 * _scale, _ey = -dsin(_turn) * 9.5 * _scale;
    for (var _l = 0; _l < 2; _l++)
    {
        draw_set_colour((_l == 0) ? _ink : c_white);
        draw_circle(_hx[_n], _hy[_n], (5.4 - _l * 1.4) * _scale, false);
    }
    for (var _l = 0; _l < 2; _l++)
    {
        draw_set_colour((_l == 0) ? _ink : _fur);
        var _h = (4.2 - _l * 1.4) * _scale;
        draw_circle(_bx - _ex, _by - _ey, _h, false);
        draw_circle(_bx + _ex, _by + _ey, _h, false);
        draw_line_width(_bx - _ex, _by - _ey, _bx + _ex, _by + _ey, _h * 2);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// The same snake on its snowboard, for a card.
function xmas_draw_boarder(_who, _x, _y, _ang, _face, _frame = 0, _scale = 1)
{
    draw_sprite_ext(spr_xmas_board, _who, _x - dsin(_ang) * 16 * _scale, _y - dcos(_ang) * 16 * _scale + 4 * _scale, _scale, _scale, _ang, c_white, 1);
    xmas_draw_snake(_who, _x, _y, _ang, _face, _frame, _scale);
}

/// Draws the pages "xmas_pick" and "xmas_games" (obj_game's Draw GUI, 640 x 360).
function xmas_games_menu_draw()
{
    with (obj_game)
    {
        var _hint = make_colour_rgb(190, 210, 255);
        var _gold = make_colour_rgb(255, 230, 120);
        var _dim = make_colour_rgb(150, 160, 200);
        var _bob = sin(frame * 0.08);
        var _online = net_mode != "", _join = xmas_net_joiner(), _first = xmas_first_snake();
        xmas_page_back();
        if (xmas_page() == "xmas_pick")
        {
            xmas_rainbow_text(320, 28, "WHERE TO?", 0.8);
            for (var _i = 0; _i < 2; _i++)
            {
                var _on = _i == xmas.game_pick;
                var _x = 40 + _i * 290, _m = _x + 135;
                xmas_card(_x, 78, _x + 270, 252, _on, _on ? make_colour_rgb(48, 58, 130) : make_colour_rgb(30, 34, 78), (_i == 0) ? 196 : 152);
                var _c = _on ? c_white : make_colour_rgb(150, 150, 180);
                if (_i == 0)
                {
                    draw_sprite_ext(spr_xmas_house, 0, _m + 62, 214, 0.62, 0.62, 0, _c, 1);
                    draw_sprite_ext(spr_xmas_tree, 0, _m - 6, 222, 1, 1, 0, _c, 1);
                    draw_sprite_ext(spr_xmas_snowman, 0, _m - 62, 222, 0.8, 0.8, 0, _c, 1);
                    draw_sprite_ext(xmas.snakes[_first].head, 0, _m - 100, 212 + (_on ? _bob * 2 : 0), 1, 1, 0, _c, 1);
                }
                else
                {
                    draw_sprite_ext(spr_xmas_pine, 0, _m - 108, 196, 0.8, 0.8, 0, _c, 1);
                    draw_sprite_ext(spr_xmas_pine, 0, _m + 108, 196, 0.8, 0.8, 0, _c, 1);
                    draw_sprite_ext(spr_xmas_cup, 0, _m, 182 + (_on ? _bob * 3 : 0), 1, 1, 0, _c, 1);
                    xmas_draw_boarder(0, _m - 40, 210, 28, 1, _on ? 2 : 0);
                    xmas_draw_boarder(1, _m + 40, 210, -28, -1, _on ? 2 : 0);
                }
                if (_on) xmas_rainbow_text(_m, 90, (_i == 0) ? "WINTER WONDERLAND" : "HISS-MAS GAMES", 0.42);
                else hud_text(_m, 90, (_i == 0) ? "WINTER WONDERLAND" : "HISS-MAS GAMES", 0.42, fa_center, _dim);
                body_text(_m, 232, (_i == 0) ? "TOGETHER" : "AGAINST EACH OTHER", _on ? _gold : _dim, fa_center);
            }
            var _about = (xmas.game_pick == 0) ? "Find the letters of the secret Christmas phrase, and ring the Great Bell." : "Peto or Sockee: who's the best? Mini-games of speed, wits, accuracy...";
            body_text(320, 272, _about, c_white, fa_center);
            if (_join) body_text(320, 294, "Your friend (the host) chooses.", make_colour_rgb(160, 255, 140), fa_center);
            else body_text(320, 294, _online ? "Online with your friend: you choose for both." : "On this PC", _hint, fa_center);
            if (_online) body_text(320, 312, touch_hint("T: chat with your friend"), _hint, fa_center);
            body_text(320, 330, (_join ? "" : "Left / Right: choose    " + xmas_hint_key("Enter", "A") + ": OK    ") + xmas_hint_key("Esc", "B") + (_online ? ": leave the room, to the main menu" : ": main menu"), _hint, fa_center);
            return;
        }

        // The event cards.
        xmas_rainbow_text(320, 26, "HISS-MAS GAMES", 0.8);
        var _all = xmas_events();
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _e = _all[_i];
            var _on = _i == xmas.event;
            var _ready = variable_struct_exists(_e, "start");
            var _x = 18 + _i * 122, _m = _x + 58;
            var _c = _on ? c_white : make_colour_rgb(150, 150, 180);
            xmas_card(_x, 80, _x + 116, 218, _on, _on ? make_colour_rgb(48, 58, 130) : make_colour_rgb(30, 34, 78), _ready ? 130 : 172);
            hud_text(_m, 88, _e.tests, 0.32, fa_center, _on ? _gold : _dim);
            if (_ready) _e.card(_m, _on, _c);
            else draw_sprite_ext(spr_xmas_present, 0, _m, 192, 0.7, 0.7, _on ? sin(frame * 0.3) * 4 : 0, _c, 1);
            body_text(_m, 199, _ready ? _e.kind : "Opens soon", _on ? _gold : _dim, fa_center);
        }
        var _e = _all[xmas.event];
        if (variable_struct_exists(_e, "start"))
        {
            hud_text(320, 230, _e.name, 0.5, fa_center, _gold);
            if (_online && !variable_struct_exists(_e, "room")) body_text(320, 252, "This one is only for two players on one PC, for now.", (xmas.note_t > 0 && (frame div 8) mod 2 == 0) ? c_white : make_colour_rgb(255, 200, 140), fa_center);
            else if (_online && !_join && xmas_room_old(_e.room)) body_text(320, 252, "Your friend's copy of the game is too old for this: send a new one.", make_colour_rgb(255, 200, 140), fa_center);
            else if (xmas_alone() && !variable_struct_exists(_e, "cpu")) body_text(320, 252, web_build() ? "Ari doesn't play this one: open the site on a computer to play it with a friend." : "Ari doesn't play this one: play it online with a friend.", (xmas.note_t > 0 && (frame div 8) mod 2 == 0) ? c_white : make_colour_rgb(255, 200, 140), fa_center);
            else body_text(320, 252, _e.about, c_white, fa_center);
            for (var _i = 0; _i < 2; _i++)
            {
                // (Online: only this PC's player. So too alone on a phone.)
                if (_online && _i != my_pid) continue;
                if (xmas_alone() && (_i == 1 || !variable_struct_exists(_e, "cpu"))) continue;
                var _sn = snakes[(_i == 0) ? _first : 1 - _first], _x = (_online || xmas_alone()) ? 320 : 170 + _i * 300;
                var _ks = (_online || _i == 0) ? "p1" : "p2", _lines = _e.keys(_ks);
                if (xmas_alone()) hud_text(_x, 268, "YOU: " + _sn.name, 0.32, fa_center, _sn.colour);
                else hud_text(_x, 268, (_online ? "YOU: " : "P" + string(_i + 1) + " ") + _sn.name + ": " + (set_uses_pad(_ks) ? "CONTROLLER" : "KEYBOARD"), 0.32, fa_center, _sn.colour);
                if (xmas_pad_missing(_i))
                {
                    var _red = (xmas.note_t > 0 && (frame div 8) mod 2 == 0) ? c_white : make_colour_rgb(255, 170, 120);
                    body_text(_x, 289, (array_length(gamepads_connected()) == 0) ? "No controller is plugged in." : "Only one controller is plugged in.", _red, fa_center);
                    body_text(_x, 302, "Plug one in, or change it with Up / Down.", _red, fa_center);
                    continue;
                }
                for (var _k = 0; _k < array_length(_lines); _k++) body_text(_x, 281 + _k * 13, _lines[_k], c_white, fa_center);
            }
        }
        else
        {
            hud_text(320, 236, "A PRESENT FOR LATER", 0.5, fa_center, _gold);
            body_text(320, 264, "An event of " + string_lower(_e.tests) + ". No peeking!", (xmas.note_t > 0) ? make_colour_rgb(255, 170, 120) : c_white, fa_center);
        }
        if (_online)
        {
            body_text(108, 294, _join ? "Your friend (the host) chooses." : "You choose for both.", make_colour_rgb(160, 255, 140), fa_center);
            body_text(532, 294, touch_hint("T: chat with your friend"), _hint, fa_center);
        }
        if (_join) body_text(320, 338, "Up / Down: keyboard or controller    " + xmas_hint_key("Esc", "B") + ": back", _hint, fa_center);
        else if (xmas_alone()) body_text(320, 338, "Left / Right: choose    OK: play    BACK: back", _hint, fa_center);
        else body_text(320, 338, "Left / Right: choose    Up / Down: keyboard or controller    " + xmas_hint_key("Enter", "A") + ": play" + (variable_struct_exists(_e, "levels") ? " (1 - " + string(_e.levels) + ": level)" : "") + "    " + xmas_hint_key("Esc", "B") + ": back", _hint, fa_center);
        // Who won how many.
        if (xmas.medals[0] + xmas.medals[1] > 0)
        {
            draw_sprite_ext(spr_xmas_cup, 0, 320, 76, 0.3, 0.3, 0, c_white, 1);
            hud_text(306, 60, "PETO " + string(xmas.medals[0]), 0.34, fa_right, snakes[0].colour);
            hud_text(334, 60, string(xmas.medals[1]) + " SOCKEE", 0.34, fa_left, snakes[1].colour);
        }
        if (xmas.rival_ask) xmas_rival_draw(_e.name);
    }
}
