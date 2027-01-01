/// WINTER WONDERLAND ONLINE: two snakes on two PCs, over the game's own online link (see "Online
/// game" in obj_game's Create, and scr_net).
///
/// It works like the rest of the online game: the host runs the world, and each PC runs its own
/// snake, so its keys answer at once. The game already shares the snakes, the creatures, the
/// bosses, the items and the scores. This adds what only Christmas has:
///  - who sits in the sleigh or at a cannon, and where that cannon points (both ways);
///  - the wyverns, the snowballs and what the two bosses are up to (from the host);
///  - things that happen once, as the game's numbered events, their names starting with an x.
/// All of it hangs on to the ordinary online game from here (xmas_net_init), so nothing in the
/// normal game had to change for it.
///
/// From CHRISTMAS TIME, the room shows the Christmas pages once both PCs are linked (see "The pages in a room").
/// From 2 PLAYERS > ONLINE it's the usual room, where the host can choose a Christmas game with Up / Down too.
/// What the Hiss-mas Games have in common online is at the end of this script; the rest of it is in
/// scr_xmas_race_net, scr_xmas_word_net, scr_xmas_snow_net, scr_xmas_gods_net and scr_xmas_skate_net. If it isn't Christmas on the friend's PC (see XMAS_MODE), Christmas
/// arrives there with the host's game.

#macro XNET_MARK 0x584D         // the last two bytes of a packet with a Christmas part
#macro XNET_NO_SEAT 65535
#macro XROOM_USUAL 0            // the games of a room (xmas.room)
#macro XROOM_WONDERLAND 1
#macro XROOM_WORD 2
#macro XROOM_RACE 3
#macro XROOM_SNOW 4
#macro XROOM_GODS 5
#macro XROOM_SKATE 6
#macro XROOM_ORDER [XROOM_USUAL, XROOM_WONDERLAND, XROOM_RACE, XROOM_WORD, XROOM_SNOW, XROOM_GODS, XROOM_SKATE]     // as Up / Down goes through them
#macro XEVENT_MARK 0x5857       // the last two bytes of a packet with a part of a Hiss-mas Game
#macro XNET_SLEIGH 65534
#macro XNET_BOSS_ID 60000       // Sir Meltsalot's net_id: he isn't one of the room's own things

/// The states of the two bosses, as numbers for the packets.
function xmas_net_states()
{
    static _all = ["", "hop", "throw", "nose", "roll", "dizzy",
                   "stalk", "aim", "charge", "stuck", "crouch", "leap", "slam", "howl", "sky", "dive"];
    return _all;
}

/// Hangs Christmas on to the online game. Called by xmas_init (obj_game), in season or not.
function xmas_net_init()
{
    xmas.room = XROOM_USUAL;    // the room's game (the host's choice)
    xmas.room_sent = "";        // what the friend was told
    xmas.from_page = false;     // the online page was reached from CHRISTMAS TIME
    xmas.room_page = "";        // the Christmas page the room shows ("": the usual room)
    xmas.keys_from = "";        // the Controls page was opened from "xmas_snakes": on the "title", or "online"
    xmas.event_serial = 0;      // counts the Hiss-mas Games played online, so a packet of an old one is known
    // (In one of them there's no level to send. See also xmas_event_net_write.)
    xmas.write_world = net_write_world;
    net_write_world = function(_b) { if (!xmas_event_net_state()) xmas.write_world(_b); };
    xmas.peer_tick = -1;        // the newest Christmas part read
    xmas.shots_gone = {};       // joiner: snowballs already used up here

    xmas.net_apply_event = net_apply_event;
    xmas.net_event = net_event;
    net_event = function(_e)
    {
        // (A new level tells the friend that it's Winter Wonderland.)
        if (_e.t == "level" && xmas.playing) _e.xm = 1;
        xmas.net_event(_e);
    };
    net_apply_event = function(_e) { if (!xmas_net_event(_e)) xmas.net_apply_event(_e); };

    xmas.net_update = net_update;
    net_update = function() { xmas_net_room(); xmas_event_net_check(); xmas.net_update(); };

    // Enter in the room: the game the host chose.
    xmas.new_game = new_game;
    new_game = function(_first_level = 0)
    {
        if (net_mode == "host" && state == "online" && xmas.room == XROOM_WORD) xmas_word_net_begin(_first_level);
        else if (net_mode == "host" && state == "online" && xmas.room == XROOM_RACE) xmas_race_net_begin(true);
        else if (net_mode == "host" && state == "online" && xmas.room == XROOM_SNOW) xmas_snow_net_begin(true);
        else if (net_mode == "host" && state == "online" && xmas.room == XROOM_GODS) xmas_gods_net_begin(true);
        else if (net_mode == "host" && state == "online" && xmas.room == XROOM_SKATE) xmas_skate_net_begin(_first_level);
        else if (net_mode == "host" && state == "online" && xmas.room == XROOM_WONDERLAND && !xmas.playing) xmas_start();
        else xmas.new_game(_first_level);
    };

    // A packet's Christmas part goes after the rest of it.
    xmas.send_game = net.send_game;
    net.send_game = function(_buf, _offset, _size) { xmas.send_game(_buf, _offset, xmas_net_write(_buf, _offset, _size)); };
    net.on_game = function(_buf, _offset, _size)
    {
        net_receive(_buf, _offset, _size);
        xmas_net_read(_buf, _offset, _size);
        xmas_event_net_read(_buf, _offset, _size);
    };
}

/// True on the joiner's PC.
function xmas_net_joiner() { return obj_game.net_mode == "client"; }

/// Sends event _e to the other PC, if this one is the host of an online game.
function xmas_net_tell(_e) { if (obj_game.net_mode == "host") obj_game.net_event(_e); }

/// A message about the world: the host's (the game passes it on), or this PC's when offline.
function xmas_say(_text, _frames = 150, _p = undefined) { if (!xmas_net_joiner()) obj_game.say(_text, _frames, _p); }

/// Clears the messages, for something that happens to both. (The host's go for the joiner too.)
function xmas_clear()
{
    if (xmas_net_joiner()) return;
    obj_game.clear_messages();
    xmas_net_tell({ t: "xclr" });
}

/// The keys snake _p plays with here: "p1" or "p2". (Online, each PC's snake has the first ones.)
function xmas_keys(_p) { return (obj_game.net_mode != "") ? "p1" : control_set(_p.pid, obj_game.players_n); }

/// True if one of this PC's snakes is within _far pixels of (_x, _y).
function xmas_near(_x, _y, _far)
{
    var _near = false;
    with (obj_player) if (!remote && point_distance(x, y, _x, _y) < _far) _near = true;
    return _near;
}

// ---------- The room ----------

/// Every step: in the usual room the host picks the game with Up / Down; and the friend is told what the
/// host has chosen, and on which page.
function xmas_net_room()
{
    // (2 PLAYERS > ONLINE has the usual room, CHRISTMAS TIME the Christmas pages.)
    if (state == "title" && menu_page == "duo") { xmas.room = XROOM_USUAL; xmas.from_page = false; }
    if (state != "title" || menu_page != "keys") xmas.keys_from = "";
    if (net.state != "connected") xmas.room_page = "";
    if (state != "online" || online_mode != "room" || net.state != "connected") { xmas.room_sent = ""; return; }
    if (net_mode != "host") return;
    var _at = 0;
    if (xmas.from_page)
    {
        if (xmas.room_page == "") { xmas.room_page = "xmas_snakes"; xmas.row = 0; }
        if (xmas.room_page == "xmas_pick") _at = xmas.game_pick;
        if (xmas.room_page == "xmas_games") _at = xmas.event;
    }
    else if (xmas.on && !chat_open && !note_open)
    {
        var _menu = menu_input();
        if (_menu.up || _menu.down)
        {
            var _all = XROOM_ORDER, _n = array_length(_all);
            xmas.room = _all[(array_get_index(_all, xmas.room) + (_menu.down ? 1 : _n - 1)) mod _n];
            play_sfx(sfx.select);
        }
    }
    var _now = string(xmas.room) + xmas.room_page + string(_at);
    if (xmas.room_sent == _now) return;
    xmas.room_sent = _now;
    net_event({ t: "xroom", on: xmas.room == XROOM_WONDERLAND, g: xmas.room, p: xmas.room_page, s: _at });     // (on: for copies older than g)
}

// ---------- The pages in a room ----------
//
// Reached from CHRISTMAS TIME, a room with both PCs linked shows the pages "xmas_snakes", "xmas_pick" and
// "xmas_games" (see xmas_page in scr_xmas), the same as on one PC. The host goes from one to the next, and
// both PCs show the page it's on (xmas.room_page). After a game they are back on the page it was chosen on.

/// One step of the page in the room (obj_game). False if there is none: then it's the usual room.
function xmas_room_step(_menu)
{
    if (xmas.room_page == "" || net_mode == "") return false;
    _menu.ok = enter_pressed() || any_pad_pressed(gp_face1) || any_pad_pressed(gp_start);      // (Space waves to the friend)
    if (xmas.room_page == "xmas_snakes") xmas_snakes_step(_menu); else xmas_games_menu_step(_menu);
    return true;
}

/// Draws it (obj_game's Draw GUI). False if there is none.
function xmas_room_draw()
{
    if (xmas_page() == "" || net_mode == "" || net.state != "connected") return false;
    if (xmas.room_page == "xmas_snakes") xmas_snakes_draw(); else xmas_games_menu_draw();
    return true;
}

/// The room's code and how good the link is, at height _y.
function xmas_room_draw_link(_y)
{
    var _n = obj_game.net;
    if (_n.peer_version != 0 && _n.peer_version != NET_VERSION)
        body_text(320, _y, ((_n.peer_version < NET_VERSION) ? "Your friend has an OLDER copy of the game" : "YOUR copy of the game is older than your friend's") + ": some things may not match.", make_colour_rgb(255, 230, 140), fa_center);
    else body_text(320, _y, "Room " + _n.code + "    Connected    Ping " + ((_n.ping_ms < 0) ? "..." : string(round(_n.ping_ms)) + " ms"), make_colour_rgb(140, 255, 140), fa_center);
}

/// The host starts game _room (XROOM_...) for both, in level _level.
function xmas_room_play(_room, _level = 0)
{
    with (obj_game)
    {
        xmas.room = _room;
        players_n = 2;
        new_game(_level);
    }
}

/// True if the friend's copy of the game is too old for game _room.
function xmas_room_old(_room) { return (_room == XROOM_WORD && xmas_word_net_old()) || (_room == XROOM_RACE && xmas_race_net_old()) || (_room == XROOM_SNOW && xmas_snow_net_old()) || (_room == XROOM_GODS && xmas_gods_net_old()) || (_room == XROOM_SKATE && xmas_skate_net_old()); }

/// Leaves the room, to the online page.
function xmas_room_leave()
{
    with (obj_game)
    {
        net.stop();
        net_end();
        xmas.room_page = "";
        online_mode = "menu";
    }
}

/// Esc on the online page: the page before it, CHRISTMAS TIME or 2 PLAYERS.
function xmas_online_back() { return obj_game.xmas.from_page ? "xmas" : "duo"; }

/// The room's Christmas part: which game it is, and the snakes in their hats. (Called by
/// obj_xmas_ctrl, over the game's own screen.)
function xmas_net_draw_room()
{
    with (obj_game)
    {
        if (state != "online" || online_mode != "room" || xmas.room_page != "") return;
        if (net.state != "connected")
        {
            if (xmas.room != XROOM_USUAL && net.role == "host") xmas_rainbow_text(320, 226, xmas.from_page ? "CHRISTMAS TIME" : xmas_net_room_name(), 0.6);
            return;
        }
        var _host = (net.role == "host");
        if (xmas.room != XROOM_USUAL)
        {
            for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
            var _mine = _host ? character : 1 - net_lobby_c;
            for (var _i = 0; _i < 2; _i++)
            {
                var _s = (_i == _mine) ? 2 : 1.6;
                draw_sprite_ext(xmas.snakes[_i].head, 0, 230 + _i * 180, 168 + sin(frame * 0.1 + _i * 3) * 3, _s, _s, 0, c_white, 1);
            }
        }
        draw_set_alpha(0.55);
        draw_set_colour(make_colour_rgb(20, 10, 50));
        draw_roundrect(120, 332, 520, 357, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        var _y = 337;
        // (A long name takes some of the room of the words before it.)
        var _long = xmas.room == XROOM_SKATE;
        if (_host) body_text(134, _y + 2, _long ? "Up / Down:" : "Up / Down: choose the game", make_colour_rgb(190, 210, 255), fa_left);
        else body_text(134, _y + 2, _long ? "The game:" : "Your friend's game:", make_colour_rgb(190, 210, 255), fa_left);
        if (xmas.room != XROOM_USUAL) xmas_rainbow_text(_long ? 356 : 400, _y + (_long ? 2 : 0), xmas_net_room_name(), _long ? 0.35 : 0.42);
        else hud_text(400, _y, "THE USUAL GAME", 0.42, fa_center);
        if (_host && xmas_room_old(xmas.room))
        {
            draw_set_colour(make_colour_rgb(60, 10, 30));
            draw_roundrect(110, 254, 530, 296, false);
            draw_set_colour(c_white);
            body_text(320, 267, "Your friend's game is too old for " + xmas_net_room_name() + ": send a new one.", make_colour_rgb(255, 200, 140), fa_center);
        }
    }
}

function xmas_net_room_name()
{
    switch (obj_game.xmas.room)
    {
        case XROOM_WORD: return "LETTER HISS-TERIA";
        case XROOM_RACE: return "DOWNHILL HISS";
        case XROOM_SNOW: return "BEST SERVED COLD";
        case XROOM_GODS: return "GODS REST YE MERRY";
        case XROOM_SKATE: return "ROCKIN' AROUND THE HISS-MAS TREE";
    }
    return "WINTER WONDERLAND";
}

// ---------- Things that happen once ----------

/// An event from the other PC (obj_game). True if it was Christmas's own.
function xmas_net_event(_e)
{
    switch (_e.t)
    {
        case "level":
            // A new game: the usual one, or (xm) Winter Wonderland.
            if (xmas.playing) xmas_end();
            if (!variable_struct_exists(_e, "xm")) return false;
            if (!xmas.on) xmas_setup();
            xmas_lend();
            xmas.peer_tick = -1;
            xmas.shots_gone = {};
            xmas.net_apply_event(_e);
            // Its phrase: the word with its space.
            var _all = xmas_phrases();
            for (var _i = 0; _i < array_length(_all); _i++) if (string_replace_all(_all[_i], " ", "") == word) xmas.phrase = _all[_i];
            return true;
        case "xroom":
            xmas.room = _e[$ "g"] ?? (_e.on ? XROOM_WONDERLAND : XROOM_USUAL);
            // (p and s: the page the host is on and what's chosen there. A copy older than these has no pages.)
            xmas.room_page = _e[$ "p"] ?? "";
            if (xmas.room_page != "" && !xmas.on) xmas_setup();
            if (xmas.room_page == "xmas_pick") xmas.game_pick = _e.s;
            if (xmas.room_page == "xmas_games") xmas.event = min(_e.s, array_length(xmas_events()) - 1);
            return true;
        case "xback":
            // The friend's Esc on the cards: both go back.
            if (net_mode == "host" && state == "online" && xmas.room_page == "xmas_games") xmas_page_go("xmas_pick");
            return true;
        case "xw": xmas_event_net_event(_e); return true;
    }
    if (string_char_at(_e.t, 1) != "x") return false;
    if (!xmas.playing) return true;
    switch (_e.t)
    {
        // ----- from the host -----
        case "xclr": clear_messages(); break;
        case "xs": xmas_net_heard(_e.n); break;
        case "xorn":
            burst(_e.x, _e.y - 34, make_colour_rgb(190, 235, 255), 18);
            xmas_make(_e.x, _e.y, obj_xmas_ornament, { image_index: _e.c, by: undefined });
            break;
        case "xhang":
            with (obj_xmas_ornament) if (image_index == _e.c) instance_destroy();
            with (obj_xmas_bigtree) hang_at(_e.x, _e.y, _e.c, _e.p, undefined);
            break;
        case "xsanta": xmas_make(_e.x, _e.y, obj_xmas_santa, {}, 60); break;
        case "xice": with (obj_xmas_icedrop) if (net_id == _e.i) shiver(); break;
        case "xkiss": with (obj_xmas_mistletoe) if (net_id == _e.i) kiss(); break;
        case "xfin": with (obj_xmas_present) open_up(undefined); break;
        case "xdeer":
            var _l = net_find(obj_letter, _e.i);
            if (_l != noone) with (_l) { y = _e.low; base_y = _e.low; ystart = _e.low; }
            with (obj_xmas_ctrl) deer_freed(_e.x, _e.f, _e.s);
            break;
        case "xmelt":
            with (obj_xmas_boss) instance_destroy();
            play_music(lvl.music);
            play_sfx(sfx.boss_win);
            with (obj_xmas_ctrl) snowman_melted(_e.x, _e.y, _e.f);
            break;

        // ----- from the joiner -----
        case "xfire":
            var _by = pl[1].inst;
            if (net_mode != "host" || !instance_exists(_by)) break;
            xmas_make(_e.x, _e.y, obj_xmas_shot, { vx: _e.vx, vy: _e.vy, by: _by });
            xmas_sfx("cannon");
            part_particles_create(ps, _e.x, _e.y, pt_dust, 10);
            with (obj_xmas_cannon) if (net_id == _e.i) kick = 12;
            break;
        case "xparry": with (obj_xmas_shot) if (xid == _e.i && hostile) send_back(other.pl[1].inst); break;
        case "xhit":
            with (obj_xmas_shot) if (xid == _e.i) { part_particles_create(other.ps, x, y, other.pt_dust, 10); instance_destroy(); }
            break;
    }
    return true;
}

// ---------- Sounds of the host's world ----------

/// Plays sound _e of something in the host's world (a boss, a wyvern, an elf...). The joiner hears it
/// too, if its snake is near. (Hits and knock-outs it hears already.)
function xmas_world_sfx(_e)
{
    var _g = obj_game;
    _g.play_sfx(_e);
    if (_g.net_mode != "host" || array_length(_g.pl) < 2) return;
    var _p = _g.pl[1].inst;
    if (!instance_exists(_p) || point_distance(_p.x, _p.y, x, y) > 1400) return;
    var _name = xmas_net_sound_name(_g.sfx, _e);
    if (_name != "") { _g.net_event({ t: "xs", n: "s" + _name }); return; }
    _name = xmas_net_sound_name(_g.xmas.sfx, _e);
    if (_name != "") _g.net_event({ t: "xs", n: "x" + _name });
}

/// The name of sound _e in _set ("" if it isn't there).
function xmas_net_sound_name(_set, _e)
{
    var _names = variable_struct_get_names(_set);
    for (var _i = 0; _i < array_length(_names); _i++) if (_set[$ _names[_i]] == _e) return _names[_i];
    return "";
}

/// The joiner: plays the sound the host told it about.
function xmas_net_heard(_n)
{
    var _set = (string_char_at(_n, 1) == "x") ? xmas.sfx : sfx;
    _n = string_delete(_n, 1, 1);
    if (variable_struct_exists(_set, _n)) play_sfx(_set[$ _n]);
}

// ---------- What changes all the time ----------

/// Adds Christmas's part to a packet of _size bytes in _b (from _off). Returns its new size.
function xmas_net_write(_b, _off, _size)
{
    if (xmas_event_net_state()) return xmas_event_net_write(_b, _off, _size);
    if (!xmas.playing || array_length(pl) != 2 || (state != "play" && state != "paused" && state != "clear")) return _size;
    var _from = _off + _size;
    buffer_seek(_b, buffer_seek_start, _from);
    buffer_write(_b, buffer_u16, net_level_serial);
    buffer_write(_b, buffer_u32, net_tick_no);

    // This PC's snake: its seat, and the cannon's aim and meter.
    var _me = pl[my_pid].inst;
    var _seat = instance_exists(_me) ? xmas_seat_of(_me) : noone;
    var _gun = _seat != noone && _seat.object_index == obj_xmas_cannon;
    buffer_write(_b, buffer_u16, (_seat == noone) ? XNET_NO_SEAT : (_gun ? _seat.net_id : XNET_SLEIGH));
    buffer_write(_b, buffer_s16, _gun ? round(_seat.aim * 10) : 0);
    buffer_write(_b, buffer_u8, _gun ? _seat.charge : 0);

    if (net_mode == "host")
    {
        // The sleigh: how far it is, and who sits where.
        var _phase = 2, _r0 = 0, _r1 = 0;
        with (obj_xmas_sled)
        {
            _phase = (state == "done") ? 2 : ((state == "go" || go_t > 0) ? 1 : 0);
            if (instance_exists(riders[0])) _r0 = riders[0].pid + 1;
            if (instance_exists(riders[1])) _r1 = riders[1].pid + 1;
        }
        buffer_write(_b, buffer_u8, _phase);
        buffer_write(_b, buffer_u8, _r0);
        buffer_write(_b, buffer_u8, _r1);

        // The bosses.
        var _n = instance_number(obj_xmas_boss);
        buffer_write(_b, buffer_u8, _n);
        with (obj_xmas_boss)
        {
            buffer_write(_b, buffer_u8, max(0, array_get_index(xmas_net_states(), state)));
            buffer_write(_b, buffer_u8, round(size * 200));
            buffer_write(_b, buffer_s16, round(roll_a) mod 360);
            buffer_write(_b, buffer_string, (quote_t > 0) ? quote : "");
        }
        _n = instance_number(obj_xmas_dreadnose);
        buffer_write(_b, buffer_u8, _n);
        with (obj_xmas_dreadnose)
        {
            buffer_write(_b, buffer_u8, max(0, array_get_index(xmas_net_states(), state)));
            buffer_write(_b, buffer_u8, phase);
            buffer_write(_b, buffer_string, (quote_t > 0) ? quote : "");
        }

        // The wyverns and the snowballs.
        buffer_write(_b, buffer_u8, instance_number(obj_xmas_wyvern));
        with (obj_xmas_wyvern)
        {
            buffer_write(_b, buffer_u16, xid);
            buffer_write(_b, buffer_s16, round(x));
            buffer_write(_b, buffer_s16, round(y));
            buffer_write(_b, buffer_s8, dir);
            buffer_write(_b, buffer_u8, col);
            buffer_write(_b, buffer_u8, parry_t);
            buffer_write(_b, buffer_u8, flee ? 1 : 0);
            buffer_write(_b, buffer_s8, (avoid_t > 0) ? sign(avoid_to) : 0);
            buffer_write(_b, buffer_string, (quote_t > 0) ? quote : "");
        }
        _n = min(instance_number(obj_xmas_shot), 40);
        buffer_write(_b, buffer_u8, _n);
        for (var _i = 0; _i < _n; _i++) with (instance_find(obj_xmas_shot, _i))
        {
            buffer_write(_b, buffer_u16, xid);
            buffer_write(_b, buffer_s16, round(x));
            buffer_write(_b, buffer_s16, round(y));
            buffer_write(_b, buffer_f32, vx);
            buffer_write(_b, buffer_f32, vy);
            buffer_write(_b, buffer_u8, hostile ? 1 : 0);
        }
    }
    buffer_write(_b, buffer_u16, buffer_tell(_b) - _from);
    buffer_write(_b, buffer_u16, XNET_MARK);
    return buffer_tell(_b) - _off;
}

/// Reads Christmas's part of a packet of _size bytes in _b (from _off), if it has one.
function xmas_net_read(_b, _off, _size)
{
    if (net_mode == "" || !xmas.playing || array_length(pl) != 2 || _size < 20) return;
    var _end = _off + _size - 4;
    if (buffer_peek(_b, _end + 2, buffer_u16) != XNET_MARK) return;
    var _len = buffer_peek(_b, _end, buffer_u16);
    if (_len > _size - 4) return;
    buffer_seek(_b, buffer_seek_start, _end - _len);
    if (buffer_read(_b, buffer_u16) != (net_level_serial & 65535)) return;      // (from a level that's over)
    var _tick = buffer_read(_b, buffer_u32);
    if (_tick <= xmas.peer_tick) return;        // (late)
    xmas.peer_tick = _tick;

    // The other snake's seat.
    var _me = pl[my_pid].inst, _mate = pl[1 - my_pid].inst;
    if (!instance_exists(_me)) _me = noone;
    if (!instance_exists(_mate)) _mate = noone;
    var _seat = buffer_read(_b, buffer_u16);
    var _aim = buffer_read(_b, buffer_s16) / 10;
    var _charge = buffer_read(_b, buffer_u8);
    xmas_net_cannons(_me, _mate, _seat, _aim, _charge);
    if (net_mode == "host")
    {
        with (obj_xmas_sled) if (state == "wait" && go_t == 0 && _mate != noone)
        {
            var _k = array_get_index(riders, _mate);
            if (_seat == XNET_SLEIGH && _k == -1) { _k = (riders[0] == noone) ? 0 : 1; if (riders[_k] == noone) { riders[_k] = _mate; _mate.xmas_seat = id; rest_t = 6; } }
            else if (_seat != XNET_SLEIGH && _k != -1) { riders[_k] = noone; _mate.xmas_seat = noone; }
        }
        return;
    }

    // ----- the rest is the host's world, for the joiner -----
    var _phase = buffer_read(_b, buffer_u8);
    var _r = [buffer_read(_b, buffer_u8) - 1, 0];
    _r[1] = buffer_read(_b, buffer_u8) - 1;
    with (obj_xmas_sled) net_riders(_phase, _r, _me, _mate);

    var _states = xmas_net_states();
    repeat (buffer_read(_b, buffer_u8))
    {
        var _st = buffer_read(_b, buffer_u8), _sz = buffer_read(_b, buffer_u8) / 200, _ra = buffer_read(_b, buffer_s16), _q = buffer_read(_b, buffer_string);
        with (obj_xmas_boss)
        {
            state = _states[_st];
            size = _sz;
            roll_a = _ra;
            hw = ((state == "roll") ? 38 : 44) * size;
            hh = ((state == "roll") ? 40 : 80) * size;
            xmas_net_quote(_q);
        }
    }
    repeat (buffer_read(_b, buffer_u8))
    {
        var _st = buffer_read(_b, buffer_u8), _ph = buffer_read(_b, buffer_u8), _q = buffer_read(_b, buffer_string);
        with (obj_xmas_dreadnose) { state = _states[_st]; phase = _ph; xmas_net_quote(_q); }
    }

    var _seen = {};
    repeat (buffer_read(_b, buffer_u8))
    {
        var _id = buffer_read(_b, buffer_u16), _x = buffer_read(_b, buffer_s16), _y = buffer_read(_b, buffer_s16);
        var _dir = buffer_read(_b, buffer_s8), _col = buffer_read(_b, buffer_u8), _par = buffer_read(_b, buffer_u8);
        var _flee = buffer_read(_b, buffer_u8) == 1, _lean = buffer_read(_b, buffer_s8), _q = buffer_read(_b, buffer_string);
        _seen[$ string(_id)] = true;
        var _w = noone;
        with (obj_xmas_wyvern) if (xid == _id) _w = id;
        if (_w == noone) _w = xmas_make(_x, _y, obj_xmas_wyvern, { dir: _dir, lane: 0, col: _col, xid: _id });
        with (_w)
        {
            net_tx = _x;
            net_ty = _y;
            dir = _dir;
            col = _col;
            parry_t = _par;
            flee = _flee;
            avoid_t = abs(_lean);
            avoid_to = _lean * 78;
            xmas_net_quote(_q);
        }
    }
    with (obj_xmas_wyvern) if (!variable_struct_exists(_seen, string(xid))) instance_destroy();

    _seen = {};
    repeat (buffer_read(_b, buffer_u8))
    {
        var _id = buffer_read(_b, buffer_u16), _x = buffer_read(_b, buffer_s16), _y = buffer_read(_b, buffer_s16);
        var _vx = buffer_read(_b, buffer_f32), _vy = buffer_read(_b, buffer_f32), _bad = buffer_read(_b, buffer_u8) == 1;
        var _key = string(_id);
        _seen[$ _key] = true;
        if (variable_struct_exists(xmas.shots_gone, _key)) continue;
        var _s = noone;
        with (obj_xmas_shot) if (xid == _id) _s = id;
        if (_s == noone)
        {
            _s = xmas_make(_x, _y, obj_xmas_shot, { vx: _vx, vy: _vy, by: noone, xid: _id });
            with (obj_xmas_cannon) if (gunner != _me && point_distance(x, y - 40, _x, _y) < 140) kick = 12;
        }
        _s.net_tx = _x;
        _s.net_ty = _y;
        _s.vx = _vx;
        _s.vy = _vy;
        _s.hostile = _bad;
    }
    with (obj_xmas_shot) if (!variable_struct_exists(_seen, string(xid))) { part_particles_create(other.ps, x, y, other.pt_dust, 8); instance_destroy(); }
}

/// The words of this boss or wyvern, as the host has them now ("" for none).
function xmas_net_quote(_q)
{
    if (_q == "") { quote_t = 0; return; }
    quote = _q;
    quote_t = 14;       // (until the next packets, even if a few get lost)
}

/// The other PC's snake _mate is at the cannon numbered _seat (or at none).
function xmas_net_cannons(_me, _mate, _seat, _aim, _charge)
{
    if (_mate == noone) return;
    var _at = noone;
    with (obj_xmas_cannon)
    {
        if (net_id == _seat) _at = id;
        else if (gunner == _mate) { gunner = noone; charge = 0; }
    }
    if (_at == noone) { if (_seat == XNET_NO_SEAT) _mate.xmas_seat = noone; return; }
    with (_at)
    {
        if (_me != noone && gunner == _me)
        {
            // Both climbed on at the same moment: the host's snake was first.
            if (!xmas_net_joiner()) return;
            leave(_me);
            _me.vy = -7;
        }
        gunner = _mate;
        _mate.xmas_seat = id;
        aim = _aim;
        charge = _charge;
        kick *= 0.8;
    }
}

// ---------- The Hiss-mas Games online ----------
// What the race, the word contest, the snowball duel, the temple heist and the skating have in common. Each is a struct with a serial
// (HissRaceOnline, HissWordOnline, HissSnowOnline, HissGodsOnline, and what xmas_skate_net_make makes), which has write(_b) and read(_b) for its part of the packets, and heard(_e) for its events.
// Those all go as { t: "xw", k: what, n: serial }.

/// True if obj_game's state is a Hiss-mas Game's.
function xmas_event_net_state()
{
    var _s = obj_game.state;
    return _s == "xword" || _s == "xrace" || _s == "xsnow" || _s == "xgods" || _s == "xskate";
}

/// The Hiss-mas Game played now, on this PC or online, or undefined.
function xmas_event_now()
{
    var _g = obj_game;
    switch (_g.state)
    {
        case "xword": return _g.xmas.contest;
        case "xrace": return _g.xmas.race;
        case "xsnow": return _g.xmas.duel;
        case "xgods": return _g.xmas.heist;
        case "xskate": return _g.xmas.skate;
    }
    return undefined;
}

/// The Hiss-mas Game played online now, or undefined.
function xmas_event_online()
{
    if (obj_game.net_mode == "") return undefined;
    var _ev = xmas_event_now();
    return (is_struct(_ev) && variable_struct_exists(_ev, "serial")) ? _ev : undefined;
}

/// Frees it, with its music back to normal (obj_game).
function xmas_event_net_free()
{
    if (music_id != -1) audio_sound_pitch(music_id, 1);
    switch (state)
    {
        case "xword": xmas_word_free(); break;
        case "xrace": xmas_race_free(); break;
        case "xsnow": xmas_snow_free(); break;
        case "xgods": xmas_gods_free(); break;
        case "xskate": xmas_skate_free(); break;
    }
}

/// Nobody has paused any more (obj_game).
function xmas_event_net_carry_on()
{
    if (net_pause_me || net_pause_peer) audio_resume_all();
    net_pause_me = false;
    net_pause_peer = false;
}

/// Both PCs: back to the room, still connected (on the page it was on: the cards, from CHRISTMAS TIME).
function xmas_event_net_close()
{
    with (obj_game)
    {
        xmas_event_net_carry_on();
        xmas_event_net_free();
        play_music("mus_xmas.ogg");     // (an event may have had a song of its own)
        state = "online";
        online_mode = "room";
    }
}

/// This player goes back to the room, and the other one with it. (obj_game)
function xmas_event_net_leave(_ev)
{
    play_sfx(sfx.select);
    net_event({ t: "xw", k: "room", n: _ev.serial });
    xmas_event_net_close();
}

/// Every step (obj_game, before net_update): the game ends if the connection is lost.
function xmas_event_net_check()
{
    if (!xmas_event_net_state() || net_mode == "" || net.state == "connected") return;
    audio_resume_all();
    xmas_event_net_free();
    state = "netlost";
    stop_music();
}

/// Pauses _ev while either player has, with the keys to carry on or leave. True while it is paused. (obj_game)
function xmas_event_net_paused(_ev, _menu, _pause)
{
    var _was = _ev.paused;
    _ev.paused = net_pause_me || net_pause_peer;
    if (_ev.paused != _was) { if (_ev.paused) audio_pause_all(); else audio_resume_all(); }
    if (!_ev.paused) return false;
    if (keyboard_check_pressed(ord("Q")) || touch_key("quit") || any_pad_pressed(gp_select))
    {
        audio_resume_all();
        xmas_event_net_free();
        net_leave();
    }
    else if (net_pause_me && (_pause || _menu.ok)) net_pause(false);
    return true;
}

/// One step while the chat or a note has the keyboard: the game goes on, as the friend's does (obj_game).
function xmas_event_net_idle()
{
    if (is_undefined(xmas_event_online())) return;
    var _none = { ok: false, back: false };
    switch (state)
    {
        case "xword": xmas_word_net_step(_none, false); break;
        case "xrace": xmas_race_net_step(_none, false); break;
        case "xsnow": xmas_snow_net_step(_none, false); break;
        case "xgods": xmas_gods_net_step(_none, false); break;
        case "xskate": xmas_skate_net_step(_none, false); break;
    }
}

/// Event _e of a Hiss-mas Game, from the other PC (obj_game).
function xmas_event_net_event(_e)
{
    if (_e.k == "start" || _e.k == "race" || _e.k == "duel" || _e.k == "heist" || _e.k == "skate")
    {
        if (net_mode != "client") return;
        if (!xmas.on) xmas_setup();
        switch (_e.k)
        {
            case "start": xmas_word_net_open(_e.c, _e.l, _e.w, _e.n, _e.f); break;
            case "race": xmas_race_net_open(_e.c, _e.s, _e.n, _e.h); break;
            case "duel": xmas_snow_net_open(_e.c, _e.n, _e.h); break;
            case "heist": xmas_gods_net_open(_e.c, _e.n, _e.h); break;
            case "skate": xmas_skate_net_open(_e.c, _e.l, _e.n, _e.r, _e.i, _e.h); break;
        }
        return;
    }
    var _ev = xmas_event_online();
    if (is_undefined(_ev) || _ev.serial != _e.n) return;
    if (_e.k == "room") xmas_event_net_close(); else if (!xmas_howto_net_event(_ev, _e)) _ev.heard(_e);
}

/// Adds the game's part to a packet of _size bytes in _b (from _off). Returns its new size. (obj_game)
function xmas_event_net_write(_b, _off, _size)
{
    var _ev = xmas_event_online();
    if (is_undefined(_ev)) return _size;
    buffer_poke(_b, _off, buffer_u8, 2);        // (a packet without a level: see net_receive)
    var _from = _off + _size;
    buffer_seek(_b, buffer_seek_start, _from);
    buffer_write(_b, buffer_u16, _ev.serial);
    buffer_write(_b, buffer_u32, net_tick_no);
    _ev.write(_b);
    buffer_write(_b, buffer_u16, buffer_tell(_b) - _from);
    buffer_write(_b, buffer_u16, XEVENT_MARK);
    return buffer_tell(_b) - _off;
}

/// Reads the game's part of a packet, if it has one. (obj_game)
function xmas_event_net_read(_b, _off, _size)
{
    var _ev = xmas_event_online();
    if (is_undefined(_ev) || _size < 20) return;
    var _end = _off + _size - 4;
    if (buffer_peek(_b, _end + 2, buffer_u16) != XEVENT_MARK) return;
    var _len = buffer_peek(_b, _end, buffer_u16);
    if (_len > _size - 4) return;
    buffer_seek(_b, buffer_seek_start, _end - _len);
    if (buffer_read(_b, buffer_u16) != _ev.serial) return;
    var _tick = buffer_read(_b, buffer_u32);
    if (_tick <= _ev.peer_tick) return;         // (late)
    _ev.peer_tick = _tick;
    _ev.read(_b);
}

/// The pause's screen: who has paused, and the keys. _who: the friend's snake.
function xmas_event_net_draw_paused(_who)
{
    draw_set_colour(c_black);
    draw_set_alpha(0.5);
    draw_rectangle(0, 0, 640, 360, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    var _mine = obj_game.net_pause_me, _sn = obj_game.xmas.snakes[_who];
    hud_text(320, 140, _mine ? "PAUSED" : "WAIT!", 0.9, fa_center);
    if (obj_game.net_pause_peer) body_text(320, 184, _sn.nice + (_mine ? " has paused too: play carries on when you both do." : " has paused the game."), _sn.colour, fa_center);
    body_text(320, 206, (_mine ? xmas_hint_key("P", "Start") + ": carry on    " : "") + xmas_hint_key("Q", "Back") + ": leave the online game", c_white, fa_center);
}

/// What to press on the results: only the host goes on (_again). _back: Esc goes back to the room.
function xmas_event_net_draw_keys(_again, _back)
{
    if (obj_game.net_mode != "host") body_text(320, 298, "Waiting for your friend to go on...", make_colour_rgb(160, 255, 140), fa_center);
    else if ((obj_game.frame div 25) mod 2 == 0) hud_text(320, 296, xmas_hint_key("ENTER", "A") + ": " + _again, 0.42, fa_center);
    if (_back) body_text(320, 324, xmas_hint_key("Esc", "B") + ": back to " + ((obj_game.xmas.room_page != "") ? "the Hiss-mas Games" : "the room"), make_colour_rgb(190, 210, 255), fa_center);
}
