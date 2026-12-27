/// LETTER HISS-TERIA: the word contest of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on
/// one PC, on one screen, like Bubble Bobble: platforms to jump on, and letters that come and go.
///
/// Both snakes look for the same hidden word. Each has its own copy of it at its side of the screen,
/// and fills it with the letters it takes, with its body or its tongue; the first with the whole word
/// wins. A letter is gone for both once one snake has it, so taking one the other needs holds it up.
/// A wrong letter, or one it has already, costs nothing.
///
/// The whole game is one struct, obj_game.xmas.contest (HissWord), played while obj_game's state is
/// "xword". Like the race, nothing of it is in a room. The snakes move as in the levels (the numbers
/// are those of obj_player), but both alike: they run, jump, drop through platforms (Down + Jump) and
/// use their tongues. A level is an entry in xmas_word_levels.
#macro WORD_W 800               // what the screen shows (640 x 360 of the HUD's units)
#macro WORD_H 450
#macro WORD_LEFT 64             // the walls' inner sides: the snakes stay between them
#macro WORD_RIGHT 736
#macro WORD_TOP 36              // under the strip with the names
#macro WORD_FLOOR 418
#macro WORD_BRICK 20            // how thick a platform is
#macro WORD_EVERY 65            // steps from one new letter to the next
#macro WORD_POP 24              // steps a letter takes to appear: it can't be taken yet
#macro WORD_LIFE 600            // steps it stays
#macro WORD_FADE 130            // ... the last of them blinking
#macro WORD_TONGUE 104          // how far a tongue reaches
#macro WORD_FLY 30              // steps a letter flies to its place in the word

/// The levels. ledges: the platforms, each [first tile, tile after the last, y of its top] (tiles of 32;
/// the walls are tiles 0-1 and 23-24). A jump rises 138, so rows 80 apart are one jump each.
/// words: one is picked at random; wrong: how many different wrong letters are about; most: letters on
/// the screen at once.
function xmas_word_levels()
{
    static _all =
    [
        {
            words: ["SANTA", "CAROL", "HOLLY", "BELLS", "GIFTS", "SNOWY", "MERRY", "ANGEL", "CANDY", "FROST", "SCARF", "ELVES", "SKATE", "BERRY"],
            wrong: 6, most: 6,
            ledges: [[4, 9, 338], [16, 21, 338], [2, 4, 258], [10, 15, 258], [21, 23, 258], [5, 9, 178], [16, 20, 178], [11, 14, 98]],
        },
    ];
    return _all;
}

/// Starts a contest (obj_game), from its card or for another go.
function xmas_word_start()
{
    with (obj_game)
    {
        var _level = xmas_word_levels()[0];
        var _word = "";
        do { _word = _level.words[irandom(array_length(_level.words) - 1)]; } until (_word != xmas.contest_last);
        xmas.contest_last = _word;
        xmas.contest = new HissWord(character, _level, _word);
        state = "xword";
        xmas_games_music(1.06);
    }
}

function xmas_word_free() { obj_game.xmas.contest = undefined; }

/// One step of the state "xword" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_word_step(_menu, _pause) { xmas_event_step(obj_game.xmas.contest, _menu, _pause, xmas_word_start, xmas_word_free); }

/// Draws the contest over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_word_draw() { obj_game.xmas.contest.draw(); }

/// A contest. _first: player 1's snake (0 Peto, 1 Sockee); _level: from xmas_word_levels.
function HissWord(_first, _level, _word) : HissEvent() constructor
{
    level = _level;
    word = _word;
    end_t = 0;                  // steps since the word was found
    turn = irandom(1);          // whose missing letter comes next
    next_t = 10;                // steps until the next letter
    letters = [];               // on the screen: { ch, x, y, by, bob, age, by_pid (whose tongue has it, or -1), pull }
    flying = [];                // on their way to a word: { ch, x, y, pid, slot, age }
    ledges = [];                // { x1, x2, y }; the floor is the last
    spots = [];                 // where a letter can appear: [x, y]
    wrong = [];                 // the wrong letters of this contest
    snakes = [];

    for (var _i = 0; _i < array_length(level.ledges); _i++)
    {
        var _l = level.ledges[_i];
        array_push(ledges, { x1: _l[0] * TILE, x2: _l[1] * TILE, y: _l[2] });
    }
    array_push(ledges, { x1: WORD_LEFT, x2: WORD_RIGHT, y: WORD_FLOOR });

    for (var _i = 0; _i < 2; _i++)
    {
        var _s = (_i == 0) ? 1 : -1;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : 1 - _first,
            x: (_i == 0) ? WORD_LEFT + 60 : WORD_RIGHT - 60, y: WORD_FLOOR - 12, vx: 0, vy: 0,
            facing: _s, ground: true, coyote: 0, buffer: 0,
            tongue_t: 0, tongue_len: 0, blink: 0,
            len: 5, segs: [],                       // its body: how many pieces, and where they are
            got: "",                                // the letters of the word it has
            shown: array_create(string_length(_word), 0),       // each place of its word: 0 empty, then steps since it was filled
            note: "", note_t: 0, note_col: c_white,
        };
        for (var _k = 1; _k <= BODY_MAX; _k++) array_push(_p.segs, [_p.x - _s * _k * 11, _p.y + 4]);
        array_push(snakes, _p);
    }

    /// True if a letter at (_x, _y) would be clear of every platform.
    static clear_spot = function(_x, _y)
    {
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            var _l = ledges[_i];
            if (_x > _l.x1 - 18 && _x < _l.x2 + 26 && _y > _l.y - 18 && _y < _l.y + WORD_BRICK + 26) return false;
        }
        return _y > WORD_TOP + 20;
    };

    static build = function()
    {
        // On every platform, and a hop above it where there's room.
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            var _l = ledges[_i];
            for (var _x = _l.x1 + 24; _x <= _l.x2 - 24; _x += 28)
            {
                array_push(spots, [_x, _l.y - 21]);
                if (clear_spot(_x, _l.y - 68)) array_push(spots, [_x, _l.y - 68]);
            }
        }
        var _bag = [];
        var _abc = "ABCDEFGHIKLMNOPRSTUWY";
        for (var _i = 1; _i <= string_length(_abc); _i++) if (!word_has_letter(word, string_char_at(_abc, _i))) array_push(_bag, string_char_at(_abc, _i));
        _bag = array_shuffle(_bag);
        for (var _i = 0; _i < level.wrong; _i++) array_push(wrong, _bag[_i]);
    };

    // ---------- The letters ----------

    static on_screen = function(_ch)
    {
        for (var _i = 0; _i < array_length(letters); _i++) if (letters[_i].ch == _ch) return true;
        return false;
    };

    /// One of _list that isn't on the screen, at random ("" if there's none).
    static pick_new = function(_list)
    {
        var _free = [];
        for (var _i = 0; _i < array_length(_list); _i++) if (!on_screen(_list[_i])) array_push(_free, _list[_i]);
        return (array_length(_free) == 0) ? "" : _free[irandom(array_length(_free) - 1)];
    };

    /// The next letter to appear. Each snake always has one that it needs on the screen (or coming);
    /// the rest are more of those, wrong ones, and now and then any letter of the word.
    static next_letter = function()
    {
        turn = 1 - turn;
        for (var _i = 0; _i < 2; _i++)
        {
            var _need = word_hidden_letters(word, snakes[(turn + _i) mod 2].got), _there = false;
            for (var _k = 0; _k < array_length(_need); _k++) if (on_screen(_need[_k])) _there = true;
            if (!_there) return pick_new(_need);
        }
        var _r = random(1), _ch = "";
        if (_r < 0.3) _ch = pick_new(word_hidden_letters(word, snakes[turn].got));
        else if (_r < 0.42) _ch = pick_new(word_hidden_letters(word, ""));
        return (_ch != "") ? _ch : pick_new(wrong);
    };

    /// Puts letter _ch somewhere free: not right by a snake, and about as far from one as from the other.
    static put_letter = function(_ch)
    {
        var _a = snakes[0], _b = snakes[1], _best = undefined, _score_best = 100000;
        repeat (12)
        {
            var _s = spots[irandom(array_length(spots) - 1)];
            var _da = point_distance(_s[0], _s[1], _a.x, _a.y), _db = point_distance(_s[0], _s[1], _b.x, _b.y);
            if (min(_da, _db) < 90) continue;
            var _free = true;
            for (var _i = 0; _i < array_length(letters); _i++) if (point_distance(_s[0], _s[1], letters[_i].x, letters[_i].y) < 64) _free = false;
            if (!_free) continue;
            var _off = abs(_da - _db) + random(140);
            if (_off < _score_best) { _score_best = _off; _best = _s; }
        }
        if (is_undefined(_best)) return false;
        array_push(letters, { ch: _ch, x: _best[0], y: _best[1], by: _best[1], bob: random(6), age: 0, by_pid: -1, pull: 0 });
        return true;
    };

    static step_letters = function()
    {
        if (--next_t <= 0 && array_length(letters) < level.most)
        {
            var _ch = next_letter();
            // (No room for it just now: soon again.)
            next_t = (_ch == "" || put_letter(_ch)) ? WORD_EVERY : 10;
        }
        for (var _i = array_length(letters) - 1; _i >= 0; _i--)
        {
            var _l = letters[_i];
            _l.age++;
            _l.bob += 0.06;
            if (_l.by_pid < 0)
            {
                _l.y = _l.by + sin(_l.bob) * 3;
                if (_l.age > WORD_LIFE) { puff(_l.x, _l.y, 6, make_colour_rgb(150, 190, 255), 1.6); array_delete(letters, _i, 1); }
                continue;
            }
            // On a tongue: into the mouth.
            var _p = snakes[_l.by_pid], _mx = mouth_x(_p), _my = _p.y + 6;
            _l.x = lerp(_l.x, _mx, 0.3);
            _l.y = lerp(_l.y, _my, 0.3);
            if (++_l.pull > 14 || point_distance(_l.x, _l.y, _mx, _my) < 10) { array_delete(letters, _i, 1); take(_p, _l); }
        }
    };

    /// Snake _p has taken letter _l.
    static take = function(_p, _l)
    {
        if (winner >= 0) return;
        var _other = snakes[1 - _p.pid];
        if (word_has_letter(word, _l.ch) && !letter_is_guessed(_p.got, _l.ch))
        {
            _p.got += _l.ch;
            _p.len = min(BODY_MAX, _p.len + 1);
            sound("right");
            puff(_l.x, _l.y, 18, make_colour_rgb(80, 255, 120), 3);
            for (var _i = 1; _i <= string_length(word); _i++)
            {
                if (string_char_at(word, _i) == _l.ch) array_push(flying, { ch: _l.ch, x: _l.x, y: _l.y, pid: _p.pid, slot: _i - 1, age: 0 });
            }
            if (word_is_solved(word, _p.got))
            {
                winner = _p.pid;
                xmas_games_won(_p.who);
                sound("boss_win");
                _p.note_t = 0;
                _other.note_t = 0;
            }
            return;
        }
        // Nothing for this snake; but it may be one that the other needs.
        if (word_has_letter(word, _l.ch) && !letter_is_guessed(_other.got, _l.ch))
        {
            sound("snip");
            puff(_l.x, _l.y, 12, make_colour_rgb(255, 220, 60), 2.6);
            tell(_p, "DENIED!", make_colour_rgb(255, 230, 120));
            return;
        }
        sound("pop");
        puff(_l.x, _l.y, 10, make_colour_rgb(150, 160, 200), 2.2);
        if (!word_has_letter(word, _l.ch)) tell(_p, "NO " + _l.ch, make_colour_rgb(190, 200, 235), 45);
        else tell(_p, "GOT " + _l.ch, make_colour_rgb(190, 200, 235), 45);
    };

    // ---------- The snakes ----------

    static mouth_x = function(_p) { return _p.x + _p.facing * 17; };

    static tell = function(_p, _text, _col = c_white, _time = 60) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    static step = function()
    {
        t++;
        if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            if (t == 180)
            {
                phase = "go";
                t = 0;
                sound("flag");
                for (var _i = 0; _i < 2; _i++) tell(snakes[_i], "GO!", make_colour_rgb(160, 255, 140), 50);
            }
        }
        // (They take turns to go first, so neither gets every letter that both reach at once.)
        for (var _i = 0; _i < 2; _i++) move(snakes[(_i + t) mod 2]);
        if (phase == "go" && winner < 0) step_letters();
        for (var _i = array_length(flying) - 1; _i >= 0; _i--)
        {
            var _f = flying[_i];
            if (++_f.age < WORD_FLY) continue;
            snakes[_f.pid].shown[_f.slot] = 1;
            puff(slot_x(_f.pid), slot_y(_f.slot), 8, make_colour_rgb(255, 230, 120), 2);
            sound("gem");
            array_delete(flying, _i, 1);
        }
        for (var _i = 0; _i < 2; _i++) for (var _k = 0; _k < string_length(word); _k++) if (snakes[_i].shown[_k] > 0) snakes[_i].shown[_k]++;
        move_bits();
        if (winner < 0) return;
        if (++end_t mod 14 == 1 && end_t < 100) puff(random_range(WORD_LEFT + 40, WORD_RIGHT - 40), random_range(80, 260), 16, make_colour_hsv(irandom(255), 170, 255), 4);
        if (end_t >= 150) phase = "over";
    };

    /// The top of the platform that feet at _x (half as wide as _hw) come down on, from _from to _to;
    /// undefined if there's none.
    static landing = function(_x, _hw, _from, _to)
    {
        for (var _i = 0; _i < array_length(ledges); _i++)
        {
            var _l = ledges[_i];
            if (_x + _hw > _l.x1 && _x - _hw < _l.x2 && _from <= _l.y + 0.5 && _to >= _l.y) return _l.y;
        }
        return undefined;
    };

    /// One step of snake _p.
    static move = function(_p)
    {
        var _in = read_controls(_p.pid, 2);
        var _playing = phase == "go" && winner < 0;
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;

        // Running.
        var _dir = _playing ? _in.right - _in.left : 0;
        if (_dir != 0)
        {
            _p.vx = clamp(_p.vx + _dir * 0.35 * (_p.ground ? 1 : 0.7), -3.3, 3.3);
            if (_p.tongue_t == 0) _p.facing = _dir;
        }
        else if (_p.ground) _p.vx = approach(_p.vx, 0, 0.4);

        // Jumping, and dropping through a platform.
        var _drop = false;
        if (_p.ground) _p.coyote = 6; else if (_p.coyote > 0) _p.coyote--;
        if (_playing && _in.jump_pressed) _p.buffer = 6; else if (_p.buffer > 0) _p.buffer--;
        if (_p.buffer > 0 && _p.coyote > 0)
        {
            if (_in.down && _p.ground)
            {
                if (_p.y + 12 < WORD_FLOOR - 1) { _drop = true; _p.y += 2; }
            }
            else
            {
                _p.vy = -11.4;
                sound("jump");
                puff(_p.x, _p.y + 12, 4, c_white, 1.4);
            }
            _p.buffer = 0;
            _p.coyote = 0;
        }
        if (_playing && !_in.jump_held && _p.vy < -3) _p.vy *= 0.6;
        // (The winner hops for joy.)
        if (winner == _p.pid && _p.ground) _p.vy = -6;

        // Moving.
        _p.vy = min(_p.vy + 0.45, 9);
        _p.x += _p.vx;
        if (_p.x < WORD_LEFT + 10 || _p.x > WORD_RIGHT - 10) { _p.x = clamp(_p.x, WORD_LEFT + 10, WORD_RIGHT - 10); _p.vx = 0; }
        var _feet = _p.y + 12, _was_air = !_p.ground, _fall = _p.vy;
        _p.y += _p.vy;
        _p.ground = false;
        if (_p.vy >= 0 && !_drop)
        {
            var _top = landing(_p.x, 9, _feet, _p.y + 12);
            if (!is_undefined(_top))
            {
                _p.y = _top - 12;
                _p.vy = 0;
                _p.ground = true;
                if (_was_air && _fall > 4) puff(_p.x, _top, 5, c_white, 1.6);
            }
        }
        else if (_p.y - 14 < WORD_TOP) { _p.y = WORD_TOP + 14; _p.vy = max(_p.vy, 0); }

        // The tongue: out, a moment there, and back.
        if (_playing && _in.tongue && _p.tongue_t == 0) { _p.tongue_t = 1; sound("tongue"); }
        if (_p.tongue_t > 0)
        {
            var _k = ++_p.tongue_t;
            _p.tongue_len = WORD_TONGUE * ((_k <= 7) ? _k / 7 : ((_k <= 11) ? 1 : max(0, 1 - (_k - 11) / 8)));
            _p.tongue_len = min(_p.tongue_len, max(0, (_p.facing > 0) ? WORD_RIGHT - mouth_x(_p) : mouth_x(_p) - WORD_LEFT));
            if (_k > 19) { _p.tongue_t = 0; _p.tongue_len = 0; }
        }
        if (_playing) touch(_p);
        body(_p);
    };

    /// The letters that snake _p reaches: with its body they're its at once, with its tongue they come.
    static touch = function(_p)
    {
        var _mx = mouth_x(_p), _my = _p.y + 6;
        for (var _i = array_length(letters) - 1; _i >= 0; _i--)
        {
            var _l = letters[_i];
            if (_l.age < WORD_POP || _l.by_pid >= 0) continue;
            if (abs(_l.x - _p.x) < PICKUP_X && abs(_l.y - _p.y) < PICKUP_Y) { array_delete(letters, _i, 1); take(_p, _l); }
            else if (_p.tongue_t > 0 && _p.tongue_t <= 11 && point_segment_distance(_l.x, _l.y, _mx, _my, _mx + _p.facing * _p.tongue_len, _my) < 16)
            {
                _l.by_pid = _p.pid;
                sound("slurp");
            }
            if (winner >= 0) return;
        }
    };

    /// The body follows like a rope, and lies on the platforms (as update_body in obj_player).
    static body = function(_p)
    {
        var _px = _p.x - _p.facing * 9, _py = _p.y + 5;
        for (var _i = 0; _i < _p.len; _i++)
        {
            var _s = _p.segs[_i], _r = (_i == _p.len - 1) ? 5 : 8;
            _s[@ 1] += 2.2;
            var _top = landing(_s[0], 0, _s[1] + _r - 7, _s[1] + _r);
            if (!is_undefined(_top)) _s[@ 1] = _top - _r;
            var _d = point_distance(_px, _py, _s[0], _s[1]);
            if (_d > 11)
            {
                _s[@ 0] = _px + (_s[0] - _px) / _d * 11;
                _s[@ 1] = _py + (_s[1] - _py) / _d * 11;
            }
            _s[@ 0] = clamp(_s[0], WORD_LEFT + 6, WORD_RIGHT - 6);
            _px = _s[0];
            _py = _s[1];
        }
    };

    // ---------- Drawing ----------

    /// Where the places of player _pid's word are, down its wall.
    static slot_x = function(_pid) { return (_pid == 0) ? WORD_LEFT / 2 : (WORD_RIGHT + WORD_W) / 2; };
    static slot_y = function(_slot) { return 122 + _slot * min(58, 270 / max(1, string_length(word) - 1)); };

    static draw = function()
    {
        var _m = matrix_get(matrix_world), _s = 640 / WORD_W;
        matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _s, _s, 1), _m));
        draw_back();
        for (var _i = 0; _i < array_length(ledges); _i++) draw_ledge(ledges[_i]);
        for (var _i = 0; _i < 2; _i++) draw_wall(_i);
        for (var _i = 0; _i < array_length(letters); _i++) draw_letter(letters[_i]);
        for (var _i = 0; _i < 2; _i++) draw_snake(snakes[_i]);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        for (var _i = 0; _i < array_length(flying); _i++)
        {
            var _f = flying[_i], _q = _f.age / WORD_FLY;
            _q = _q * _q * (3 - 2 * _q);
            draw_bubble(lerp(_f.x, slot_x(_f.pid), _q), lerp(_f.y, slot_y(_f.slot), _q) - dsin(180 * _q) * 40, _f.ch, 1 + 0.3 * _q, slot_colour(_f.slot));
        }
        draw_strip();
        matrix_set(matrix_world, _m);
        if (phase == "over") { draw_over(); return; }
        if (paused) { draw_paused(); return; }
        if (phase == "ready")
        {
            draw_ready();
            body_text(320, 226, "Take the letters of the hidden word: the first to fill it wins!", c_white, fa_center);
        }
        else if (winner >= 0 && end_t > 40) xmas_rainbow_text(320, 110, word + "!", 1.3);
    };

    /// The night behind it all: dark, so the letters stand out.
    static draw_back = function()
    {
        var _c1 = make_colour_rgb(8, 10, 34), _c2 = make_colour_rgb(30, 40, 98);
        draw_rectangle_colour(0, 0, WORD_W, WORD_H, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 40; _i++)
        {
            draw_set_alpha(0.25 + 0.35 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
            draw_circle(WORD_LEFT + (_i * 97.3) mod (WORD_RIGHT - WORD_LEFT), WORD_TOP + (_i * 53.7) mod 230, (_i mod 7 == 0) ? 1.6 : 0.8, false);
        }
        draw_set_alpha(1);
        var _dim = make_colour_rgb(74, 82, 130);
        draw_sprite_ext(spr_xmas_bg_far, 0, -100, 214, 1, 1, 0, _dim, 1);
        draw_sprite_ext(spr_xmas_bg_near, 0, -40, 262, 1, 1, 0, _dim, 1);
        // Snow, falling gently.
        draw_set_colour(c_white);
        draw_set_alpha(0.4);
        for (var _i = 0; _i < 30; _i++) draw_circle(WORD_LEFT + (_i * 71.9 + sin(t * 0.01 + _i) * 24 + 700) mod (WORD_RIGHT - WORD_LEFT), WORD_TOP + (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod 390, 1 + (_i mod 3) * 0.5, false);
        draw_set_alpha(1);
    };

    /// A platform of bricks with a side in shadow below and to the right of it (the floor: down to the edge).
    static draw_ledge = function(_l)
    {
        var _y2 = _l.y + WORD_BRICK, _d = 9;
        if (_l.y == WORD_FLOOR)
        {
            draw_set_colour(make_colour_rgb(92, 12, 28));
            draw_rectangle(_l.x1, _y2, _l.x2, WORD_H, false);
        }
        else
        {
            draw_set_colour(make_colour_rgb(92, 12, 28));
            draw_triangle(_l.x1, _y2, _l.x1 + _d, _y2 + _d, _l.x2, _y2, false);
            draw_triangle(_l.x2, _y2, _l.x1 + _d, _y2 + _d, _l.x2 + _d, _y2 + _d, false);
            draw_set_colour(make_colour_rgb(66, 8, 24));
            draw_triangle(_l.x2, _l.y, _l.x2 + _d, _l.y + _d, _l.x2, _y2, false);
            draw_triangle(_l.x2, _y2, _l.x2 + _d, _l.y + _d, _l.x2 + _d, _y2 + _d, false);
        }
        draw_set_colour(c_white);
        for (var _x = _l.x1; _x < _l.x2; _x += TILE) draw_sprite(spr_xmas_brick, 0, _x, _l.y);
    };

    static slot_colour = function(_slot) { return make_colour_hsv((_slot * 47 + 250) mod 256, 190, 245); };

    /// Player _pid's wall, with its snake at the top and its word down it.
    static draw_wall = function(_pid)
    {
        var _x = (_pid == 0) ? 0 : WORD_RIGHT, _p = snakes[_pid];
        for (var _k = 0; _k < 2; _k++) for (var _y = WORD_TOP; _y < WORD_H; _y += TILE) draw_sprite(spr_xmas_wall, 0, _x + _k * TILE, _y);
        // (The left wall's side is in shadow, as the platforms' are.)
        if (_pid == 0)
        {
            draw_set_colour(make_colour_rgb(6, 40, 26));
            draw_rectangle(WORD_LEFT, WORD_TOP, WORD_LEFT + 5, WORD_FLOOR - 1, false);
        }
        draw_set_colour(c_black);
        draw_set_alpha(0.45);
        var _n = string_length(word), _cx = slot_x(_pid);
        draw_roundrect_ext(_cx - 27, 48, _cx + 27, slot_y(_n - 1) + 30, 26, 26, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_sprite_ext(obj_game.xmas.snakes[_p.who].head, (winner == _pid) ? 2 : ((winner >= 0) ? 3 : 0), _cx, 74, (_pid == 0) ? 1 : -1, 1, 0, c_white, 1);
        for (var _i = 0; _i < _n; _i++)
        {
            var _in = _p.shown[_i];
            if (_in == 0) { draw_sprite_ext(spr_orb, 0, _cx, slot_y(_i), 1.3, 1.3, 0, make_colour_rgb(90, 100, 140), 0.75); continue; }
            var _hop = (winner == _pid) ? sin(t * 0.2 + _i * 0.8) * 4 : 0;
            draw_bubble(_cx, slot_y(_i) + _hop, string_char_at(word, _i + 1), 1.3 + max(0, 1 - _in / 14) * 0.5, slot_colour(_i));
        }
    };

    /// Letter _ch in a glass bubble; with a colour _col, the glass is filled with it.
    static draw_bubble = function(_x, _y, _ch, _scale, _col = undefined, _alpha = 1)
    {
        draw_sprite_ext(spr_orb, 0, _x, _y, _scale, _scale, 0, c_white, _alpha);
        if (!is_undefined(_col))
        {
            draw_set_alpha(0.8 * _alpha);
            draw_circle_colour(_x, _y, 14 * _scale, _col, merge_colour(_col, c_black, 0.25), false);
            draw_set_alpha(0.75 * _alpha);
            draw_set_colour(c_white);
            draw_ellipse(_x - 9 * _scale, _y - 11 * _scale, _x - 2 * _scale, _y - 6 * _scale, false);
            draw_set_alpha(1);
        }
        hud_text(_x, _y - 11 * _scale, _ch, 0.55 * _scale, fa_center, c_white, _alpha);
    };

    static draw_letter = function(_l)
    {
        // It grows as it appears, and blinks before it goes.
        var _q = min(1, _l.age / WORD_POP), _left = WORD_LIFE - _l.age;
        var _a = (_l.by_pid < 0 && _left < WORD_FADE && (_left div 8) mod 2 == 0) ? 0.3 : 1;
        if (_q >= 1)
        {
            gpu_set_blendmode(bm_add);
            draw_set_colour(make_colour_rgb(80, 160, 255));
            draw_set_alpha((0.25 + 0.1 * sin(_l.bob * 2)) * _a);
            draw_circle(_l.x, _l.y, 20, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        draw_bubble(_l.x, _l.y, _l.ch, _q, undefined, _a * ((_q < 1) ? 0.6 : 1));
    };

    /// Snake _p, as obj_player draws itself.
    static draw_snake = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who];
        var _moving = abs(_p.vx) > 0.3 && _p.ground;
        for (var _k = _p.len; _k >= 1; _k--)
        {
            var _q = _p.segs[_k - 1], _tail = _k == _p.len;
            var _s = 1 - _k / (_p.len + 2) * 0.45 + (_tail ? 0.2 : 0);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _q[0], _q[1] + (_moving ? sin(t * 0.35 + _k * 1.1) * 1.5 : 0), _s, _s, 0, c_white, 1);
        }
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_p.tongue_t > 0 || winner == _p.pid) _f = 2; else if (winner >= 0) _f = 3;
        draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3 + (_moving ? sin(t * 0.4) : 0), _p.facing, 1, 0, c_white, 1);
        if (_p.tongue_len > 0)
        {
            var _mx = mouth_x(_p), _my = _p.y + 6, _d = _p.facing, _tx = _mx + _d * _p.tongue_len;
            draw_set_colour(make_colour_rgb(140, 10, 40));
            draw_line_width(_mx, _my, _tx, _my, 5);
            draw_set_colour(make_colour_rgb(255, 90, 130));
            draw_line_width(_mx, _my - 1, _tx, _my - 1, 3);
            draw_line_width(_tx, _my, _tx + _d * 7, _my - 5, 3);
            draw_line_width(_tx, _my, _tx + _d * 7, _my + 5, 3);
            draw_set_colour(c_white);
        }
        // (What it says takes the place of its P1 / P2.)
        if (_p.note_t > 0) hud_text(clamp(_p.x, WORD_LEFT + 50, WORD_RIGHT - 50), max(WORD_TOP + 2, _p.y - 48), _p.note, 0.42, fa_center, _p.note_col, min(1, _p.note_t / 15));
        else hud_text(_p.x, max(WORD_TOP + 2, _p.y - 42), "P" + string(_p.pid + 1), 0.3, fa_center, _sn.colour);
    };

    /// The strip at the top: who is on which side, and what to find.
    static draw_strip = function()
    {
        draw_set_colour(make_colour_rgb(8, 8, 26));
        draw_rectangle(0, 0, WORD_W, WORD_TOP - 1, false);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 2; _i++)
        {
            var _sn = obj_game.xmas.snakes[snakes[_i].who];
            hud_text((_i == 0) ? 10 : WORD_W - 10, 8, (_i == 0) ? "P1 " + _sn.name : _sn.name + " P2", 0.5, (_i == 0) ? fa_left : fa_right, _sn.colour);
        }
        hud_text(WORD_W / 2, 8, "FIND THE CHRISTMAS WORD", 0.5, fa_center, make_colour_rgb(255, 230, 120));
    };

    static draw_over = function()
    {
        if (!draw_results(obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", "PLAY AGAIN")) return;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _text = "";
            for (var _k = 1; _k <= string_length(word); _k++) _text += letter_is_guessed(_p.got, string_char_at(word, _k)) ? string_char_at(word, _k) : "-";
            draw_result(_i, _p.who, winner == _i, false, _text);
        }
        body_text(320, 104, "The word was " + word + ".", c_white, fa_center);
    };

    build();
}
