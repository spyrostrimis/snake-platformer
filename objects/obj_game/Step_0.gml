/// The run's state machine; the snake and creatures update themselves only during play.

frame++;
touch_step();
if (alt_enter_pressed()) toggle_fullscreen();
music_loop_step();
for (var _k = 0; _k < array_length(pl); _k++)
{
    var _msgs = pl[_k].messages;
    for (var _i = array_length(_msgs) - 1; _i >= 0; _i--)
    {
        // Only the oldest message counts down, so they show one after another.
        if (_i == 0) _msgs[0].life--;
        if (_msgs[_i].life <= 0) array_delete(_msgs, _i, 1);
    }
}
for (var _i = array_length(popups) - 1; _i >= 0; _i--)
{
    var _p = popups[_i];
    _p.y -= 0.6;
    _p.life -= 1;
    if (_p.life <= 0) array_delete(popups, _i, 1);
}

// Christmas: the winners' song, in the credits and on the results of the Hiss-mas Games.
xmas_music_step();

// Online chat (T) and developer notes (F3): the open box takes the keyboard (nothing below
// reads keys, and the snake stands still). See scr_chat and scr_notes.
chat_tick();
if (note_toast_t > 0) note_toast_t--;
if (!chat_open && !note_open)
{
    if (keyboard_check_pressed(ord("T")) && chat_can()) chat_open_box();
    else if (keyboard_check_pressed(vk_f3) && note_can()) note_open_box();
}
if (chat_open || note_open)
{
    if (chat_open) chat_step(); else note_step();
    if (state == "play") level_time++;
    xmas_event_net_idle();
    net_pause_sync();
    exit;
}

var _enter = menu_confirm();
var _pause = keyboard_check_pressed(ord("P")) || keyboard_check_pressed(vk_escape) || any_pad_pressed(gp_start) || touch_key("pause");
var _typing = (state == "online" && (online_mode == "type" || online_mode == "type_ip")) || (state == "title" && keys_wait);
var _menu = menu_input();
if (keyboard_check_pressed(ord("M")) && !_typing)
{
    // The music never stops for this: it just goes silent, and comes back where it is.
    sound_on = !sound_on;
    apply_music_volume();
}

// Secret code: typing JJNXT during a level skips straight to the next one (online: the host only).
// Left alone while a room code or IP is being typed, which uses keyboard_string itself.
if (!_typing)
{
    if (string_length(keyboard_string) > 20) keyboard_string = string_copy(keyboard_string, string_length(keyboard_string) - 9, 10);
    if (string_pos("jjnxt", string_lower(keyboard_string)) > 0)
    {
        keyboard_string = "";
        if ((state == "play" || state == "paused" || state == "clear") && net_mode != "client") skip_level();
    }
}

// (The end of a Christmas game: the snow that leads to the credits takes over.)
if (xmas_outro_step()) exit;

switch (state)
{
    case "title":
        title_pan += 0.6;
        switch (menu_page)
        {
            case "main":
                var _items = title_menu_items();
                var _items_n = array_length(_items);
                if (_menu.up || _menu.down) { menu_sel.main = (menu_sel.main + (_menu.down ? 1 : _items_n - 1)) mod _items_n; play_sfx(sfx.select); }
                else if (_menu.ok && menu_off(_items[menu_sel.main])) play_sfx(sfx.wrong);
                else if (_menu.ok)
                {
                    switch (_items[menu_sel.main])
                    {
                        case "1 PLAYER":       players_n = 1; menu_go("solo"); break;
                        case "2 PLAYERS":      if (web_build()) { players_n = 2; menu_go("local"); } else menu_go("duo"); break;
                        case "CHRISTMAS TIME": menu_go("xmas"); break;
                        case "WORDS":          words_page = 0; menu_go("words"); break;
                        case "OPTIONS":        menu_go("options"); break;
                        case "ABOUT":          play_sfx(sfx.select); state = "credits"; break;
                        case "QUIT GAME":      settings_save(settings); game_end(); break;
                    }
                }
                break;

            case "xmas":
                xmas_menu_step(_menu);
                break;

            case "xmas_snakes":
                xmas_snakes_step(_menu);
                break;

            case "xmas_pick":
            case "xmas_games":
                xmas_games_menu_step(_menu);
                break;

            case "solo":
                // Left / Right: Peto or Sockee.
                if (_menu.left || _menu.right)
                {
                    character = (character + (_menu.left ? -1 : 1) + array_length(snakes)) mod array_length(snakes);
                    play_sfx(sfx.select);
                }
                else if (_menu.ok) { play_sfx(sfx.select); players_n = 1; new_game(min(settings.dev_level, array_length(levels) - 1)); }
                else if (_menu.back) menu_go("main");
                break;

            case "duo":
                // Local (one PC, split screen) or online.
                if (_menu.up || _menu.down) { menu_sel.duo = 1 - menu_sel.duo; play_sfx(sfx.select); }
                else if (_menu.ok && menu_sel.duo == 0 && menu_off("LOCAL")) play_sfx(sfx.wrong);
                else if (_menu.ok)
                {
                    if (menu_sel.duo == 0) { players_n = 2; menu_go("local"); }
                    else { play_sfx(sfx.select); state = "online"; online_mode = "menu"; }
                }
                else if (_menu.back) menu_go("main");
                break;

            case "local":
                // Left / Right swaps who plays which snake.
                if (_menu.left || _menu.right) { character = 1 - character; play_sfx(sfx.select); }
                else if (_menu.ok) { play_sfx(sfx.select); players_n = 2; new_game(min(settings.dev_level, array_length(levels) - 1)); }
                else if (_menu.back) menu_go(web_build() ? "main" : "duo");
                break;

            case "words":
                // Left / Right: the group of words.
                var _groups = array_length(word_tiers());
                if (_menu.left || _menu.right) { words_page = (words_page + (_menu.left ? _groups - 1 : 1)) mod _groups; play_sfx(sfx.select); }
                else if (_menu.ok || _menu.back) menu_go("main");
                break;

            case "options":
                var _rows = options_rows();
                var _n = array_length(_rows);
                if (_menu.up || _menu.down) { menu_sel.options = (menu_sel.options + (_menu.down ? 1 : _n - 1)) mod _n; play_sfx(sfx.select); break; }
                if (_menu.back) { settings_save(settings); menu_go("main"); break; }
                var _row = _rows[menu_sel.options].name;
                var _step = (_menu.right ? 1 : 0) - (_menu.left ? 1 : 0);
                switch (_row)
                {
                    case "music":
                    case "sfx":
                        if (_step != 0)
                        {
                            settings[$ _row] = clamp(settings[$ _row] + _step, 0, 10);
                            apply_music_volume();
                            play_sfx(sfx.select);   // a click at the new effects volume
                        }
                        break;
                    case "controls":
                        if (_menu.ok) { keys_row = 0; keys_col = 0; keys_wait = false; keys_note = ""; menu_go("keys"); }
                        break;
                    case "touch":
                        if (_menu.ok) { menu_sel.touch = 0; menu_go("touch"); }
                        break;
                    case "fullscreen":
                        if (_menu.ok || _step != 0)
                        {
                            toggle_fullscreen();
                            play_sfx(sfx.select);
                        }
                        break;
                    case "dev_level":
                        if (_step != 0)
                        {
                            settings.dev_level = (settings.dev_level + _step + array_length(levels)) mod array_length(levels);
                            play_sfx(sfx.select);
                        }
                        break;
                    case "dev_lives":
                        if (_step != 0)
                        {
                            var _choices = dev_lives_choices();
                            var _at = 0;
                            for (var _i = 0; _i < array_length(_choices); _i++) if (_choices[_i] == settings.dev_lives) _at = _i;
                            settings.dev_lives = _choices[(_at + _step + array_length(_choices)) mod array_length(_choices)];
                            play_sfx(sfx.select);
                        }
                        break;
                    case "no_damage":
                    case "show_fps":
                    case "show_boxes":
                        if (_menu.ok || _step != 0) { settings[$ _row] = !settings[$ _row]; play_sfx(sfx.select); }
                        break;
                    case "notes":
                        // Left / Right: the F3 notes key on or off. Enter: open the notes folder.
                        if (_step != 0) { settings.notes_key = !settings.notes_key; play_sfx(sfx.select); }
                        else if (_menu.ok) { play_sfx(sfx.select); execute_shell_simple(game_save_id); }
                        break;
                    case "back":
                        if (_menu.ok) { settings_save(settings); menu_go("main"); }
                        break;
                }
                break;

            case "touch":
                // The touch controls: how big, how well seen, which hand, and where.
                var _n = array_length(touch_rows);
                if (_menu.up || _menu.down) { menu_sel.touch = (menu_sel.touch + (_menu.down ? 1 : _n - 1)) mod _n; play_sfx(sfx.select); break; }
                if (_menu.back) { settings_save(settings); menu_go("options"); break; }
                var _step = (_menu.right ? 1 : 0) - (_menu.left ? 1 : 0);
                switch (touch_rows[menu_sel.touch])
                {
                    case "size":
                        if (_step != 0) { settings.touch_size = clamp(settings.touch_size + _step * 10, 70, 130); play_sfx(sfx.select); }
                        break;
                    case "see":
                        if (_step != 0) { settings.touch_see = clamp(settings.touch_see + _step * 10, 20, 100); play_sfx(sfx.select); }
                        break;
                    case "left":
                        if (_menu.ok || _step != 0) { settings.touch_left = !settings.touch_left; play_sfx(sfx.select); }
                        break;
                    case "move":
                        if (_menu.ok) menu_go("touch_move");
                        break;
                    case "reset":
                        if (!_menu.ok) break;
                        var _new = settings_defaults();
                        settings.touch_size = _new.touch_size;
                        settings.touch_see = _new.touch_see;
                        settings.touch_left = _new.touch_left;
                        settings.touch_move = _new.touch_move;
                        play_sfx(sfx.select);
                        break;
                    case "back":
                        if (_menu.ok) { settings_save(settings); menu_go("options"); }
                        break;
                }
                break;

            case "touch_move":
                // (touch_drag moves them.)
                if (touch_key("reset")) { settings.touch_move = touch_move_defaults(); play_sfx(sfx.select); }
                else if (_menu.ok || _menu.back || !touch_on()) { settings_save(settings); menu_go("touch"); }
                break;

            case "keys":
                // The Controls page: row 0 picks the key set (a player), row 1 whether that player
                // plays with the keyboard or a controller, then one row per action (Left / Right
                // picks the slot, Enter waits for a new key or button, Delete clears it), then
                // Reset and Back.
                var _acts = key_actions();
                var _sets = key_sets();
                var _set_name = _sets[keys_set].name;
                var _on_pad = set_uses_pad(_set_name);
                var _binds = _on_pad ? settings.pads[$ _set_name] : settings.keys[$ _set_name];
                var _first_act = 2;
                var _reset_row = _first_act + array_length(_acts);
                var _back_row = _reset_row + 1;
                if (keys_note_t > 0) keys_note_t--;
                if (keys_wait)
                {
                    var _act = _acts[keys_row - _first_act].name;
                    if (keyboard_check_pressed(vk_escape) || any_pad_pressed(gp_start) || touch_key("back")) { keys_wait = false; play_sfx(sfx.select); break; }
                    var _k = -1;
                    if (_on_pad) _k = pad_capture();
                    else
                    {
                        _k = key_capture();
                        if (_k != -1 && key_reserved(_k))
                        {
                            keys_note = key_name(_k) + " is kept for the game (Esc, P, M, F1, F2). Press another key.";
                            keys_note_t = 150;
                            break;
                        }
                    }
                    if (_k == -1) break;
                    // The same key twice in one action's slots would be pointless: move it here.
                    var _list = _binds[$ _act];
                    for (var _i = 0; _i < KEY_SLOTS; _i++) if (_list[_i] == _k) _list[_i] = -1;
                    _list[keys_col] = _k;
                    keys_wait = false;
                    play_sfx(sfx.select);
                    var _clash = _on_pad ? pad_clashes(settings.pads, _set_name, _act, _k) : key_clashes(settings.keys, _set_name, _act, _k);
                    if (_clash) { keys_note = (_on_pad ? pad_name(_k) : key_name(_k)) + " is used for something else too (shown in red)."; keys_note_t = 180; }
                    settings_save(settings);
                    break;
                }
                if (_menu.back) { settings_save(settings); if (!xmas_keys_back()) menu_go("options"); break; }
                // Arrows only here (W / A / S / D may be keys being looked at, not menu moves).
                var _up = keyboard_check_pressed(vk_up) || any_pad_pressed(gp_padu) || touch_key("up");
                var _down = keyboard_check_pressed(vk_down) || any_pad_pressed(gp_padd) || touch_key("down");
                var _left = keyboard_check_pressed(vk_left) || any_pad_pressed(gp_padl) || touch_key("left");
                var _right = keyboard_check_pressed(vk_right) || any_pad_pressed(gp_padr) || touch_key("right");
                var _ok = enter_pressed() || any_pad_pressed(gp_face1);
                var _rows_n = _back_row + 1;
                if (_up || _down) { keys_row = (keys_row + (_down ? 1 : _rows_n - 1)) mod _rows_n; play_sfx(sfx.select); }
                else if (keys_row == 0)
                {
                    if (_left || _right) { keys_set = (keys_set + (_left ? -1 : 1) + array_length(_sets)) mod array_length(_sets); play_sfx(sfx.select); }
                }
                else if (keys_row == 1)
                {
                    // Keyboard or controller.
                    if (_left || _right || _ok)
                    {
                        settings.devices[$ _set_name] = _on_pad ? "keyboard" : "pad";
                        play_sfx(sfx.select);
                        settings_save(settings);
                        if (!_on_pad && array_length(gamepads_connected()) == 0) { keys_note = "No controller is plugged in yet: plug one in to play with it."; keys_note_t = 200; }
                    }
                }
                else if (keys_row < _reset_row)
                {
                    if (_left || _right) { keys_col = (keys_col + (_left ? -1 : 1) + KEY_SLOTS) mod KEY_SLOTS; play_sfx(sfx.select); }
                    else if (_ok) { keys_wait = true; keys_note = ""; play_sfx(sfx.select); }
                    else if (keyboard_check_pressed(vk_delete) || keyboard_check_pressed(vk_backspace) || any_pad_pressed(gp_face3))
                    {
                        var _clear = _binds[$ _acts[keys_row - _first_act].name];
                        _clear[keys_col] = -1;
                        play_sfx(sfx.select);
                        settings_save(settings);
                    }
                }
                else if (keys_row == _reset_row && _ok)
                {
                    if (_on_pad) settings.pads[$ _set_name] = pad_defaults();
                    else settings.keys[$ _set_name] = key_defaults(_set_name);
                    keys_note = _sets[keys_set].label + (_on_pad ? " controller buttons" : " keys") + " are back to the defaults.";
                    keys_note_t = 150;
                    play_sfx(sfx.select);
                    settings_save(settings);
                }
                else if (keys_row == _back_row && _ok) { settings_save(settings); if (!xmas_keys_back()) menu_go("options"); }
                break;
        }
        break;

    case "credits":
        title_pan += 0.6;
        if (xmas_credits_step(_menu)) break;
        if (_menu.ok || _menu.back) { play_sfx(sfx.select); state = "title"; menu_page = "main"; }
        break;

    case "online":
        // Host or join a room; once connected, the host picks the snakes and starts the game.
        title_pan += 0.6;
        var _esc = keyboard_check_pressed(vk_escape) || touch_key("back");
        switch (online_mode)
        {
            case "menu":
                // HOST A ROOM, JOIN WITH A CODE, JOIN BY IP (or H / J / I). Esc: back.
                var _pick = -1;
                if (_menu.up || _menu.down) { menu_sel.online = (menu_sel.online + (_menu.down ? 1 : 2)) mod 3; play_sfx(sfx.select); }
                else if (_menu.ok) _pick = menu_sel.online;
                else if (keyboard_check_pressed(ord("H"))) _pick = 0;
                else if (keyboard_check_pressed(ord("J"))) _pick = 1;
                else if (keyboard_check_pressed(ord("I"))) _pick = 2;
                if (_pick == 0)
                {
                    play_sfx(sfx.select);
                    net.host();
                    clipboard_set_text(net.code);
                    online_mode = "room";
                }
                else if (_pick == 1) { play_sfx(sfx.select); online_ip = ""; online_code = ""; touch_text_set(""); online_mode = "type"; }
                else if (_pick == 2 && menu_off("JOIN BY IP")) play_sfx(sfx.wrong);
                else if (_pick == 2) { play_sfx(sfx.select); online_ip = ""; touch_text_set(""); online_mode = "type_ip"; }
                else if (_menu.back) menu_go(xmas_online_back());
                break;

            case "type_ip":
                var _t = "", _typed = touch_text(online_ip);
                for (var _i = 1; _i <= string_length(_typed) && string_length(_t) < 15; _i++)
                {
                    var _c = string_char_at(_typed, _i);
                    if (string_pos(_c, "0123456789.") > 0) _t += _c;
                }
                touch_text_set(_t);
                online_ip = _t;
                if (enter_pressed() && string_length(_t) >= 7) { play_sfx(sfx.select); online_code = ""; touch_text_set(""); online_mode = "type"; }
                else if (_esc) { play_sfx(sfx.select); online_mode = "menu"; }
                break;

            case "type":
                online_code = net_clean_code(touch_text(online_code));
                touch_text_set(online_code);
                if (enter_pressed() && string_length(online_code) == NET_CODE_LEN)
                {
                    play_sfx(sfx.select);
                    if (online_ip != "") net.join_ip(online_ip, online_code); else net.join(online_code);
                    online_mode = "room";
                }
                else if (_esc) { play_sfx(sfx.select); online_mode = "menu"; }
                break;

            case "room":
                // The lobby: once connected, the host picks the snakes and starts the game.
                if (net.state == "connected" && net_mode == "") net_begin(net.role);
                if (net.state != "connected" && net_mode != "") net_end();
                if (keyboard_check_pressed(vk_space) && net.state == "connected") { play_sfx(sfx.jump); net.send_wave(); }
                if (xmas_room_step(_menu)) break;      // (from CHRISTMAS TIME: the Christmas pages)
                if (net_mode == "host")
                {
                    // Left / Right: the host's snake (the friend gets the other one).
                    if (_menu.left || _menu.right) { character = 1 - character; play_sfx(sfx.select); }
                    if (enter_pressed()) { play_sfx(sfx.select); players_n = 2; new_game(0); }
                    else
                    {
                        for (var _i = 0; _i < min(array_length(levels), 9); _i++)
                        {
                            if (keyboard_check_pressed(ord(string(_i + 1))) || keyboard_check_pressed(vk_numpad1 + _i))
                            {
                                play_sfx(sfx.select);
                                players_n = 2;
                                new_game(_i);
                                break;
                            }
                        }
                    }
                }
                if (_esc) { play_sfx(sfx.select); net.stop(); net_end(); online_mode = "menu"; }
                break;
        }
        break;

    case "play":
        level_time++;
        if (net_mode != "")
        {
            // Online, P / Esc pauses both games; the other player is told who paused.
            if (_pause) net_pause(true);
        }
        else if (_pause)
        {
            state = "paused";
            audio_pause_all();
        }
        // F1: back to the last checkpoint. F2: start the level over. (Offline only.)
        else if (keyboard_check_pressed(vk_f1)) respawn_at_checkpoints();
        else if (keyboard_check_pressed(vk_f2)) start_level();
        break;

    case "paused":
        // The pause menu: P (or Esc / Enter) carries on, N skips the level, Q quits to the title.
        // Online, only the player who paused can carry on (or the host skip); either can leave.
        if (net_mode != "")
        {
            if (keyboard_check_pressed(ord("Q")) || touch_key("quit")) net_leave();
            else if (net_pause_me && (keyboard_check_pressed(ord("N")) || touch_key("skip")) && net_mode == "host") skip_level();
            else if (net_pause_me && (_pause || _enter)) net_pause(false);
        }
        else if (keyboard_check_pressed(ord("Q")) || touch_key("quit"))
        {
            audio_resume_all();
            load_level(0, false);
            state = "title";
            menu_page = "main";
        }
        else if (keyboard_check_pressed(ord("N")) || touch_key("skip")) skip_level();
        else if (_pause || _enter)
        {
            state = "play";
            audio_resume_all();
        }
        break;

    case "clear":
        // Online, the joiner sees the host's tally and waits for the host to carry on.
        if (net_mode == "client") break;
        clear_t++;
        // Count each snake's bonus up like the old tally screens.
        var _counting = false;
        for (var _k = 0; _k < array_length(pl); _k++)
        {
            var _p = pl[_k];
            if (_p.shown < _p.bonus)
            {
                var _step = min(_p.bonus - _p.shown, 150);
                _p.shown += _step;
                _p.score_now += _step;
                _counting = true;
            }
        }
        if (_counting)
        {
            if (frame mod 4 == 0) play_sfx(sfx.gem);
        }
        // (Not straight away: Space and A are Jump too, and a jump still pressed coming through
        // the door would skip the screen and its tune.)
        else if (_enter && clear_t >= CLEAR_MIN_TIME)
        {
            level_index++;
            if (level_index >= array_length(levels))
            {
                state = "victory";
                xmas_clear_music();
            }
            else start_level();
        }
        break;

    case "gameover":
    case "victory":
        if (xmas_victory_step(_enter)) break;
        if (_enter)
        {
            load_level(0, false);
            // Online, back to the room, still connected, for another go.
            if (net_mode != "") { state = "online"; online_mode = "room"; }
            else { state = "title"; menu_page = "main"; }
        }
        break;

    case "netlost":
        if (_enter) net_leave();
        break;

    case "xrace":
        // The snowboard race of the Hiss-mas Games.
        title_pan += 0.6;
        xmas_race_step(_menu, _pause);
        break;

    case "xword":
        // The word contest of the Hiss-mas Games.
        xmas_word_step(_menu, _pause);
        break;

    case "xsnow":
        // The snowball duel of the Hiss-mas Games.
        xmas_snow_step(_menu, _pause);
        break;

    case "xgods":
        // The temple heist of the Hiss-mas Games.
        xmas_gods_step(_menu, _pause);
        break;

    case "xskate":
        // The ice-skating race of the Hiss-mas Games.
        xmas_skate_step(_menu, _pause);
        break;
}

// Online: pause or carry on to match both players' pauses.
net_pause_sync();
