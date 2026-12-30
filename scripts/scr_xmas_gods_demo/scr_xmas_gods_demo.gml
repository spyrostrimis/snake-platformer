/// GODS REST YE MERRY, HOW TO PLAY: the pages before a temple heist (see scr_xmas_howto), for somebody who has never
/// played such a game. The heist in their window is the real one (HissGods), so it always shows the rules, speeds and sizes
/// as they are in scr_xmas_gods; only the platforms, the gods' sleep and what comes, and when, are put there by hand, and
/// the snake is played by the script below. The snake of the player at this PC is the one that shows how it's done.
///
/// A page has a few short scenes, one after another: scenes_of lists them, set_up sets a scene up, teach says what
/// the snake presses in it, and over ends it. All places are told as d, how far they are from the side of the screen
/// where that snake lives, so player 2 sees the same, the other way round.

/// The pages' places in the list below.
enum GODSTO { PLATS, GOD, PARRY, TREATS }

/// The pages. _first: player 1's snake; _me: the player whose snake shows it (online: this PC's).
function xmas_gods_howto(_first, _me)
{
    static _run = { acts: ["left", "right"], label: ["RUN"] };
    static _jump = { acts: ["jump"], label: ["JUMP"] };
    static _pages =
    [
        {
            title: "THE PLATFORMS",
            text: ["Each of you has your own side. The floor falls, and platforms come and go: they shake",
                   "before they fall. Gold ones glide, and cracked ice soon breaks under you."],
            keys: [_run, _jump, { acts: ["down"], label: ["DOWN + JUMP:", "DROP THROUGH"] }],
        },
        {
            title: "ROB THE SLEEPING GOD",
            text: ["Is the god asleep? Hit the gem on its forehead with your tongue, and take the diamond",
                   "home to your tree. The first with " + string(GODS_WIN) + " wins! The column turns, and brings another god."],
            keys: [{ acts: ["tongue"], label: ["TONGUE:", "HIT THE GEM"] }, _run, _jump],
        },
        {
            title: "PARRY",
            text: ["A god that is awake breathes magic at you, and it blows you away. Look at it and press",
                   "parry, and off it flies to your rival! What comes from behind still hits you."],
            keys: [{ acts: ["parry"], label: ["PARRY"] }, { acts: ["left", "right"], label: ["LOOK AT", "THE MAGIC"] }],
        },
        {
            title: "THE TREATS",
            text: ["The pepper-mushroom gives you a giant tongue for " + string(PEPPER_LONG div 60) + " seconds.",
                   "The reindeer cookie gives you high jumps for " + string(GODS_LEAP div 60) + " seconds: keep jump held!"],
            keys: [{ acts: ["tongue"], label: ["TONGUE"] }, { acts: ["jump"], label: ["HOLD: JUMP", "HIGHER"] }, _run],
        },
    ];
    return new HissHowTo("GODS REST YE MERRY", _pages, method({ first: _first, me: _me }, function(_page) { return new HissGodsDemo(first, me, _page); }));
}

/// The heist in the window of page _page (a GODSTO).
function HissGodsDemo(_first, _me, _page) : HissGods(_first) constructor
{
    page = _page;
    teacher = _me;              // the snake that shows it; the other one is its rival
    mirrored = false;           // (left is left for both players)
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    lit = { left: 0, right: 0, down: 0, jump: 0, tongue: 0, parry: 0 };
    ticks = 0;                  // steps, counting those left out in slow motion
    at = 0;                     // the scene
    scene = "";                 // ... its name
    scene_t = 0;                // ... and steps since it began
    part = 0;                   // how far it is
    part_t = 0;                 // ... and steps since then
    close_t = -1;               // steps until it's over, once all was shown
    slow = false;               // slow motion
    stones = [];                // the platforms on the teacher's side, in the order they were laid
    gem_on = undefined;         // the one the next diamond lands on
    cam = [0, 0, GODS_W];       // what the window shows: from this d and y, and so wide...
    cam_to = [0, 0, GODS_W];    // ... and where that is going

    label = function(_pid) { return (cam[2] > 900) ? "" : ((_pid == teacher) ? "YOU" : "RIVAL"); };
    // (Not the beeps of 3, 2, 1.)
    sound = function(_name) { if (!quiet && !(phase == "ready" && _name == "select")) obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!quiet) xmas_sfx(_name); };

    // (Too small to read from far away; and with the cookie it says what the hint says.)
    gods_draw_note = draw_note;
    draw_note = function(_p) { if (cam[2] < 900 && scene != "cookie") gods_draw_note(_p); };

    // Nothing comes by itself.
    grow = function(_pid) {};
    needed = function(_l) { return false; };
    step_items = function() {};
    ride_pace = function() { return 0; };
    gem_flies = function(_g)
    {
        _g.on = gem_on;
        _g.off = 0;
        _g.from_x = _g.x;
        _g.from_y = _g.y;
        _g.age = 0;
    };

    controls = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, parry: false };
        if (_p.pid != teacher) return _c;
        teach(_p, _c);
        // (Blown away or on its way back it can't do anything.)
        if (winner >= 0 || _p.out_t > 0 || _p.blown_t > 0) return { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, parry: false };
        if (_c.left) lit.left = 4;
        if (_c.right) lit.right = 4;
        if (_c.down) lit.down = 4;
        if (_c.jump_pressed) lit.jump = 12;
        if (_c.jump_held && _p.lift) lit.jump = 4;
        if (_c.tongue) lit.tongue = 16;
        if (_c.parry) lit.parry = 24;
        return _c;
    };

    gods_step = step;
    step = function()
    {
        // (In slow motion every other step is left out.)
        ticks++;
        if (slow && ticks mod 2 == 0) return;
        var _names = ["left", "right", "down", "jump", "tongue", "parry"];
        for (var _i = 0; _i < 6; _i++) if (lit[$ _names[_i]] > 0) lit[$ _names[_i]]--;
        scene_t++;
        part_t++;
        for (var _i = 0; _i < 3; _i++) cam[_i] += (cam_to[_i] - cam[_i]) * 0.07;
        // The gods do only what the scene is about: none gets furious, and they only breathe their magic on its own page.
        for (var _i = 0; _i < 4; _i++)
        {
            gods[_i].fury = -1;
            if (page != GODSTO.PARRY) gods[_i].cast = 0;
        }
        cast_wait[1 - teacher] = 9999;
        if (page != GODSTO.PARRY || part > 0) cast_wait[teacher] = 9999;
        if (scene != "turn" || part > 0) turn_wait = 9999;
        gods_step();
        // (The floor is gone: it begins.)
        if (phase == "ready" && t > GODS_FALLEN + 6) phase = "go";
        if (close_t > 0) close_t--;
        // (The last number is only in case something didn't happen.)
        if (close_t != 0 && scene_t < 900) return;
        if (at + 1 < array_length(scenes_of())) set_up(at + 1); else done = true;
    };

    // ---------- The scenes ----------

    /// The scenes of this page.
    static scenes_of = function()
    {
        static _all = [["floor", "shake", "gold", "ice"], ["awake", "turn", "home"], ["blown", "parry", "behind"], ["pepper", "cookie"]];
        return _all[page];
    };

    /// Sets scene _at up.
    static set_up = function(_at)
    {
        at = _at;
        scene = scenes_of()[_at];
        scene_t = 0;
        part = 0;
        part_t = 0;
        close_t = -1;
        slow = false;
        hint = "";
        phase = "go";
        play_t = 0;
        winner = -1;
        end_t = 0;
        shake = 0;
        magic = [];
        plats = [];
        stones = [];
        rubble = [];
        things = [];
        flying = [];
        bits = [];
        turn_t = 0;
        turn_dir = 1;
        turn_wait = 9999;
        quarter = _at;
        // (Its gem is as high as a tongue on a platform at 420.)
        head_y = 420 - 6 + GODS_GEM_Y;
        ride = darccos(1 - 2 * (GODS_LOW - head_y) / (GODS_LOW - GODS_HIGH));
        for (var _i = 0; _i < 4; _i++) { gods[_i].state = "awake"; gods[_i].t = 9999; gods[_i].shield = 0; gods[_i].cast = 0; gods[_i].up = false; gods[_i].raged = false; }
        var _me = snakes[teacher], _it = snakes[1 - teacher];
        place(_me, 58, ledge);
        place(_it, 58, ledge);
        look(10, 248, 640);
        switch (scene)
        {
            case "floor":
                phase = "ready";
                t = 12;
                for (var _i = 0; _i < 4; _i++) gods[_i].state = (_i mod 2 == 1) ? "sleep" : "awake";
                quarter = 0;
                look(0, 0, GODS_W);
                break;
            case "shake":
                lay("plain", 185, 520, 48);
                lay("plain", 312, 470, 48, 0, 0, 200, 200 + 50 + GODS_PLAT_WARN);
                lay("plain", 440, 420, 48);
                place(_me, 312, stones[1]);
                break;
            case "gold":
                lay("plain", 160, 510, 48);
                lay("glide", 300, 465, 48, 44, 0.026);
                lay("plain", 446, 420, 48);
                place(_me, 150, stones[0]);
                break;
            case "ice":
                lay("plain", 200, 500, 48);
                lay("crack", 350, 460, 48);
                place(_me, 190, stones[0]);
                break;

            case "awake":
            case "turn":
                lay("plain", 185, 520, 48);
                lay("plain", 312, 470, 48);
                lay("plain", 440, 420, 48);
                place(_me, 456, stones[2]);
                gem_on = stones[1];
                quarter = 0;
                if (scene == "turn") { _me.sack = [god_of(teacher)]; turn_wait = GODS_GRIND + 45; }
                break;
            case "home":
                lay("plain", 185, 520, 48);
                lay("plain", 312, 470, 48);
                lay("plain", 440, 420, 48);
                place(_me, 330, stones[1], -1);
                _me.sack = [3];
                for (var _i = 0; _i < GODS_WIN - 1; _i++) array_push(_me.gems, _i mod 4);
                _me.shown = GODS_WIN - 1;
                break;

            case "blown":
            case "parry":
            case "behind":
                for (var _i = 0; _i < 2; _i++) lay("plain", 170, 520, 48, 0, 0, 100, 99999, _i);
                for (var _i = 0; _i < 2; _i++) lay("plain", 330, 455, 64, 0, 0, 100, 99999, _i);
                place(_me, 345, stones[1], (scene == "behind") ? -1 : 1);
                place(_it, 320, stones[1]);
                cast_wait[teacher] = 45;
                break;

            case "pepper":
                lay("plain", 170, 510, 32);
                lay("plain", 290, 420, 80);
                place(_me, 266, stones[1]);
                gods[god_of(teacher)].state = "sleep";
                gem_on = stones[0];
                treat("pepper", 318, stones[1]);
                break;
            case "cookie":
                look(10, 205, 640);
                lay("plain", 190, 530, 64);
                lay("plain", 392, 350, 48);
                place(_me, 178, stones[0]);
                treat("cookie", 228, stones[0]);
                break;
        }
        // (The first scene, and what a new one shows, is there at once.)
        for (var _i = 0; _i < 3; _i++) cam[_i] = cam_to[_i];
    };

    /// The window goes to where it shows the stage from _d and _y on, so wide (its shape is always the window's).
    static look = function(_d, _y, _wide) { cam_to = [_d, _y, _wide]; };

    /// A platform on player _pid's side (the teacher's), _age steps old, that falls when it's _life.
    static lay = function(_kind, _d, _y, _half, _sway = 0, _pace = 0, _age = 100, _life = 99999, _pid = teacher)
    {
        var _l = { pid: _pid, kind: _kind, d: _d, y: _y, half: _half, sway: _sway, pace: _pace, age: _age, life: _life, fire: 0, held: 0, home_d: _d, home_y: _y };
        array_push(plats, _l);
        if (_pid == teacher) array_push(stones, _l);
    };

    /// Snake _p stands at _d on platform _on, looking to the column (_way 1) or to its own side, with nothing going on.
    static place = function(_p, _d, _on, _way = 1)
    {
        static _none = ["vx", "vy", "coyote", "buffer", "tongue_t", "tongue_len", "tongue_cd", "long_t", "high_t", "blown_t", "safe_t", "fresh_t", "parry_t", "parry_cd", "parry_safe", "parry_flash", "out_t", "unpack", "shown", "glow", "note_t"];
        for (var _i = 0; _i < array_length(_none); _i++) _p[$ _none[_i]] = 0;
        _p.x = from_side(_p.pid, _d);
        _p.y = _on.y - 12;
        _p.on = _on;
        _p.facing = _p.side * _way;
        _p.ground = true;
        _p.lift = false;
        _p.poked = false;
        _p.parried = false;
        _p.parry_air = false;
        _p.gone = false;
        _p.tongue_max = GODS_TONGUE;
        _p.sack = [];
        _p.gems = [];
        for (var _k = 0; _k < array_length(_p.segs); _k++) _p.segs[_k] = [_p.x - _p.facing * (_k + 1) * 9, _p.y + 4];
    };

    /// A mushroom or a cookie for the teacher, at _d on platform _on.
    static treat = function(_kind, _d, _on)
    {
        array_push(things, { kind: _kind, pid: teacher, god: 0, x: from_side(teacher, _d), y: _on.y - 10, on: _on, off: _d - _on.d, state: "rest", age: 20, vy: 0, pull: 0, life: 9999 });
    };

    /// All was shown: the scene ends in _n steps.
    static over = function(_n) { if (close_t < 0) close_t = _n; };

    /// The scene goes on to its next part.
    static next = function() { part++; part_t = 0; };

    // ---------- What the teacher does ----------

    /// What it presses now goes in _c.
    static teach = function(_p, _c)
    {
        var _g = gods[god_of(teacher)];
        switch (scene)
        {
            case "floor":
                if (part == 0)
                {
                    hint = (t < GODS_QUAKE) ? "EACH HAS THEIR OWN SIDE..." : "... BUT THE FLOOR FALLS!";
                    if (phase == "go") next();
                }
                else if (part == 1)
                {
                    hint = "PLATFORMS COME AND GO";
                    // (On both sides, one after another.)
                    static _come = [[185, 520], [312, 470], [440, 420]];
                    if (part_t mod 16 == 1 && part_t < 48) for (var _i = 0; _i < 2; _i++) lay("plain", _come[part_t div 16][0], _come[part_t div 16][1], 48, 0, 0, 0, 99999, _i);
                    if (part_t == 75) look(10, 248, 640);
                    if (part_t > 120) next();
                }
                else
                {
                    hint = (_p.on == stones[2] && _p.ground) ? "HERE YOU REACH THE GOD!" : "JUMP UP TO THE COLUMN";
                    if (part == 5) over(60);
                    else if (leap(_p, _c, stones[part - 2])) next();
                }
                break;

            case "shake":
                var _l = stones[1];
                if (part == 0 && shaking(_l) && part_t > 80) next();
                hint = (part == 0) ? (shaking(_l) ? "IT SHAKES..." : "STANDING SAFELY?") : ((_l.age < _l.life) ? "... GET OFF!" : "JUST IN TIME!");
                if (part == 1 && leap(_p, _c, stones[2])) { if (_l.age >= _l.life) over(50); }
                break;

            case "gold":
                hint = (part < 2) ? "GOLD ONES GLIDE" : "IT CARRIES YOU ALONG";
                if (part == 0 && scene_t > 45 && leap(_p, _c, stones[1])) next();
                if (part == 1 && part_t > 30) next();
                // (Off it goes from the side that's near.)
                if (part == 2 && part_t > 50 && stones[1].d > 325) next();
                if (part == 3 && leap(_p, _c, stones[2])) over(40);
                break;

            case "ice":
                if (part == 0) { hint = "CRACKED ICE..."; if (scene_t > 45 && leap(_p, _c, stones[1])) next(); }
                else if (part == 1) { hint = "... BREAKS UNDER YOU!"; if (_p.out_t > 0) next(); }
                else { hint = "DOWN YOU GO: BACK TO YOUR TREE"; if (_p.out_t == 0) over(45); }
                break;

            case "awake":
                switch (part)
                {
                    case 0:
                        hint = "AWAKE? A SHIELD STOPS YOU";
                        if (scene_t == 60) lick(_p, _c);
                        if (_g.shield > 0) next();
                        break;
                    case 1:
                        hint = (part_t < 60) ? "AWAKE? A SHIELD STOPS YOU" : "WAIT UNTIL IT SLEEPS...";
                        if (part_t == 60) _g.t = 1;
                        if (asleep(_g)) next();
                        break;
                    case 2:
                        hint = "NOW! TONGUE ITS GEM!";
                        if (part_t == 65) lick(_p, _c);
                        if (array_length(things) > 0) next();
                        break;
                    case 3:
                        hint = "A DIAMOND: FETCH IT!";
                        if (part_t > GODS_GEM_FLY - 6 && leap(_p, _c, stones[1])) run(_p, _c, stones[1].d);
                        if (array_length(_p.sack) > 0) next();
                        break;
                    case 4: hint = "IT'S IN YOUR SACK!"; over(70); break;
                }
                break;

            case "turn":
                switch (part)
                {
                    case 0:
                        hint = (turn_wait > GODS_GRIND) ? "YOU ROBBED IT: NOW IT'S AWAKE" : "THE COLUMN SHAKES...";
                        if (turn_t > 0) next();
                        break;
                    case 1: hint = "... AND TURNS!"; if (turn_t == 0) next(); break;
                    default:
                        // (It would stay awake a little longer.)
                        if (part_t == 75) _g.t = 1;
                        hint = (part_t < 75) ? "ANOTHER GOD, STILL AWAKE" : (asleep(_g) ? "NOW YOU CAN ROB THIS ONE!" : "IT GETS SLEEPY...");
                        if (asleep(_g)) over(75);
                        break;
                }
                break;

            case "home":
                if (winner >= 0) { hint = string(GODS_WIN) + " ON YOUR TREE: YOU WIN!"; over(130); break; }
                hint = "CARRY IT HOME: DON'T FALL!";
                if (scene_t < 45) break;
                if (part == 0 && leap(_p, _c, stones[0])) next();
                if (part == 1) leap(_p, _c, ledge);
                break;

            case "blown":
                if (part == 0 && array_length(magic) > 0) next();
                if (part == 1 && _p.blown_t > 0) next();
                hint = (part == 0) ? ((_g.cast > 0) ? "ITS GEM GLOWS..." : "AN ANGRY GOD") : ((part == 1) ? "... MAGIC!" : "IT BLOWS YOU AWAY!");
                if (part == 2) over(75);
                break;

            case "parry":
                var _m = (array_length(magic) > 0) ? magic[0] : undefined;
                if (part == 0 && !is_undefined(_m)) next();
                if (part == 1 && !is_undefined(_m) && _m.back) { next(); look(0, 0, GODS_W); }
                if (part == 2 && snakes[1 - teacher].blown_t > 0) next();
                hint = ["LOOK AT THE MAGIC...", "... AND PARRY!", "BACK IT FLIES...", "... TO YOUR RIVAL!"][part];
                slow = part == 1 && nears(_p, _m, 150);
                if (part == 1) guard(_p, _c, _m);
                if (part == 3) over(80);
                break;

            case "behind":
                var _m = (array_length(magic) > 0) ? magic[0] : undefined;
                if (part == 0 && !is_undefined(_m)) next();
                if (part == 1 && _p.blown_t > 0) next();
                hint = (part == 2) ? "NO SHIELD BEHIND YOU!" : "LOOKING THE OTHER WAY?";
                slow = part == 1 && nears(_p, _m, 150);
                if (part == 1) guard(_p, _c, _m);
                if (part == 2) over(85);
                break;

            case "pepper":
                if (part == 0)
                {
                    hint = "THE PEPPER-MUSHROOM";
                    if (scene_t > 45) run(_p, _c, 330);
                    if (_p.long_t > 0) next();
                }
                else if (part == 1)
                {
                    hint = "A GIANT TONGUE!";
                    if (part_t < 40) run(_p, _c, 330);
                    if (part_t == 70) lick(_p, _c);
                    if (array_length(things) > 0) next();
                }
                else { hint = "IT REACHES FROM FAR AWAY!"; over(85); }
                break;

            case "cookie":
                if (part == 0)
                {
                    hint = "THE REINDEER COOKIE";
                    if (scene_t > 45) run(_p, _c, 238);
                    if (_p.high_t > 0) next();
                }
                else if (part == 1)
                {
                    hint = "HOLD JUMP, AND UP YOU GO!";
                    if (part_t > 50 && leap(_p, _c, stones[1])) next();
                }
                else { hint = "HIGHER THAN EVER!"; over(70); }
                break;
        }
    };

    /// Presses the key to the column (_way 1), or to the snake's own side.
    static press = function(_p, _c, _way) { if (_way == _p.side) _c.right = true; else _c.left = true; };

    /// Snake _p runs to _d, and stops there.
    static run = function(_p, _c, _d)
    {
        var _to = _d - from_side(_p.pid, _p.x), _v = _p.vx * _p.side;
        if (abs(_to) < 4 || (_p.ground && _v * _to > 0 && sqr(_v) / 0.8 >= abs(_to))) return;
        press(_p, _c, sign(_to));
    };

    /// Snake _p jumps onto platform _l, from where it lands in its middle, or from the edge of the one it's on. True once it's there.
    static leap = function(_p, _c, _l)
    {
        if (_p.ground && _p.on == _l) return true;
        var _d = from_side(_p.pid, _p.x);
        if (!_p.ground)
        {
            _c.jump_held = _p.vy < 0;
            if (abs(_l.d - _d) > 12) press(_p, _c, sign(_l.d - _d));
            return false;
        }
        // How long it's in the air, and where the platform is by then.
        var _pull = (_p.high_t > 0) ? SNOW_LIFT : 0.45, _time = 11.4 / _pull + sqrt(max(0, 2 * (sqr(11.4) / 2 / _pull - (_p.y + 12 - _l.y)) / 0.45));
        var _to = ((_l.kind == "glide") ? _l.home_d + _l.sway * sin((_l.age + _time - GODS_PLAT_POP) * _l.pace) : _l.d) - _d, _way = sign(_to);
        press(_p, _c, _way);
        if (abs(_to) > 3.3 * _time && _way * (_d - _p.on.d) < _p.on.half - 6) return false;
        _c.jump_pressed = true;
        _c.jump_held = true;
        return false;
    };

    static lick = function(_p, _c) { _c.tongue = true; };

    /// True if magic _m is nearer to snake _p than _r.
    static nears = function(_p, _m, _r) { return !is_undefined(_m) && point_distance(_m.x, _m.y, _p.x, _p.y) < _r; };

    /// Snake _p parries magic _m just in time.
    static guard = function(_p, _c, _m) { _c.parry = _p.parry_t == 0 && nears(_p, _m, GODS_PARRY_R + GODS_CAST_SPEED * (PARRY_WIND + 3)); };

    // ---------- Drawing ----------

    /// Fills the window.
    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _s = HOWTO_W / cam[2], _x = -((teacher == 0) ? cam[0] : GODS_W - cam[0] - cam[2]) * _s, _y = -cam[1] * _s;
        draw_field(matrix_multiply(matrix_build(_x, _y, 0, 0, 0, 0, _s, _s, 1), _m), matrix_multiply(matrix_build(_x, _y, 0, 0, 0, 0, _s * GODS_W / 960, _s * GODS_W / 960, 1), _m));
        matrix_set(matrix_world, _m);
        // (From far away their names would be too small.)
        if (cam[2] > 900) for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i];
            hud_text(clamp(_x + _p.x * _s, 24, HOWTO_W - 24), _y + _p.y * _s - 24, (_i == teacher) ? "YOU" : "RIVAL", 0.32, fa_center, obj_game.xmas.snakes[_p.who].colour);
        }
        // (A dark band, so what is said can be read over anything.)
        if (hint != "")
        {
            draw_set_colour(make_colour_rgb(10, 8, 30));
            draw_set_alpha(0.5);
            draw_rectangle(-1, 9, HOWTO_W + 1, 31, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        if (slow) hud_text(HOWTO_W / 2, HOWTO_H - 15, "SLOW MOTION", 0.28, fa_center, make_colour_rgb(190, 210, 255));
        // (Each scene comes out of the dark. The first one does it by itself.)
        if (at == 0 || scene_t > 10) return;
        draw_set_colour(c_black);
        draw_set_alpha(1 - scene_t / 11);
        draw_rectangle(-1, -1, HOWTO_W + 1, HOWTO_H + 1, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    set_up(0);
}
