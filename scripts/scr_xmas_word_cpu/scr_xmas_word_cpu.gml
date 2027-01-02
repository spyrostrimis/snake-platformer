/// LETTER HISS-TERIA AGAINST THE COMPUTER: the word contest (scr_xmas_word) with Ari (see scr_xmas_cpu) as player 2, in every level.
///
/// xmas_word_cpu_join puts him into an ordinary contest. Only player 2's keys come from cpu_decide(), which each step looks at the
/// level as a player would and says what it presses:
///  - the map: where a snake can stand (segs), and from where it gets to where with a jump or over an edge (links). It's found by trying it
///    out in his head (cpu_try, which moves as HissWord's move does), a bit in each step while 3, 2, 1 is counted, and kept for the next time.
///    So a new level needs nothing here.
///  - what he sees (cpu_look): letters, pumpkins, flowers that stir and mushrooms, each after a moment, and what he thinks of it: a player
///    doesn't know the word either, so he may think that a letter is in it when it isn't, and the other way round (cpu_opinion).
///  - a plan (cpu_plan): the one he can have soonest, and the way there; and then he goes (cpu_go), jump by jump.
///  - on the way he uses his tongue when something good is in its reach (cpu_lick), and minds the bees, the ghosts, the honey and the
///    Queen Bee, if he notices them (cpu_guard).

/// How good he is: easy, normal and hard.
function xmas_word_cpu_skills()
{
    static _all =
    [
        // react: steps until he sees something new; think: steps between two plans; wits: how often he's right about a letter being in the
        // word; deny: how often he goes for a letter that only the rival needs; tongue: how often he uses it for what's in its reach;
        // settle: steps he stands before a jump (0: he jumps as he runs); rest: steps he rests after a letter (from, to); dodge: how
        // much of the time he minds his enemies; eyes: how often he sees a pumpkin's trick; tap: steps between two presses when he's stuck;
        // confuse: steps until he gets used to left being right; wise: how well he leaves to the rival what the rival will have sooner.
        { react: 90, think: 40, wits: 0.55, deny: 0.05, tongue: 0.15, settle: 16, rest: [90, 190], dodge: 0.35, eyes: 0.25, tap: 22, confuse: 110, wise: 0 },
        { react: 64, think: 30, wits: 0.72, deny: 0.15, tongue: 0.35, settle: 8,  rest: [60, 135], dodge: 0.6,  eyes: 0.5,  tap: 15, confuse: 64,  wise: 0.4 },
        { react: 38, think: 20, wits: 0.88, deny: 0.45, tongue: 0.7,  settle: 1,  rest: [25, 70],  dodge: 0.8,  eyes: 0.8,  tap: 10, confuse: 32,  wise: 1 },
    ];
    return _all;
}

/// Puts Ari into the contest _game, as player 2. _level: how good he is (1 to 3).
function xmas_word_cpu_join(_game, _level)
{
    static _maps = {};          // the map of each level played so far
    with (_game)
    {
        minds = [];             // what each snake has in mind, if the computer plays it
        for (var _i = 0; _i < 2; _i++) array_push(minds,
        {
            skill: xmas_word_cpu_skills()[_level - 1],
            seen: [],                           // what's about: see cpu_look
            wrong: "",                          // the letters he knows aren't in the word
            think: 0,                           // steps until he plans again
            goal: undefined,                    // { rec (of seen; undefined: just a stroll), way (one of its ways) }
            path: [], at: 0,                    // the links that lead there, and which of them is next
            aim: undefined,                     // in the air: the x he steers to
            rest: 0, still: 0, wait: 0, fail: 0,        // steps he still rests; stands before a jump; waits for an enemy to go; and couldn't do what he wanted
            bad: {},                            // links that didn't work, and until when he leaves them alone
            minding: true, mind_t: 0,           // whether he minds his enemies now, and until when
            swapped: 0,                         // steps since a ghost swapped his left and right
            lick_t: 0,                          // steps until he may think of his tongue again
        });
        // segs: { id, x1, x2 (where its middle can be), y (the ground), end1, end2 (whether it can go over that end) }
        // links: for each seg, those that start there: { id, from, to, x (where), jump, out (or over the edge: which way), aim, t (how long it takes) }
        map = _maps[$ string(level_at)];

        controls = function(_p) { return (_p.pid == 0) ? read_controls(0, 1) : cpu_decide(_p); };
        key_set = function(_p) { return (_p.pid == 0) ? "p1" : ""; };
        label = function(_pid) { return (_pid == 0) ? "YOU" : "CPU"; };
        word_tap_text = tap_text;
        tap_text = function(_p) { return (_p.pid == 0) ? word_tap_text(_p) : ""; };
        award = function(_who) { obj_game.xmas.cpu_won[winner]++; array_push(obj_game.xmas.word_won, { at: level_at, who: _who }); };

        word_step = step;
        step = function() { if (!map.done) cpu_map_more(2500); word_step(); };

        word_take = take;
        take = function(_p, _l)
        {
            word_take(_p, _l);
            // (What a letter was, both see.)
            if (!word_has_letter(word, _l.ch)) for (var _i = 0; _i < 2; _i++) if (string_pos(_l.ch, minds[_i].wrong) == 0) minds[_i].wrong += _l.ch;
            var _b = minds[_p.pid];
            _b.rest = irandom_range(_b.skill.rest[0], _b.skill.rest[1]);
            _b.think = 0;
            if (winner >= 0) tell(snakes[1], (winner == 1) ? choose("HISS HISS HISS!", "TOO EASY!", "I KNEW IT!") : choose("THAT'S NOT A WORD!", "I'M TELLING GRANDMA!", "YOU PEEKED!"), snake_colour(), 150);
            else if (_p.pid == 1 && word_has_letter(word, _l.ch) && _p.note_t == 0 && random(1) < 0.3) tell(_p, choose("MINE!", "HEH HEH!", "YOINK!"), snake_colour(), 50);
        };
        snake_colour = function() { return obj_game.xmas.snakes[ARI].colour; };

        // He has words of his own.
        word_tell = tell;
        tell = function(_p, _text, _col = c_white, _time = 60)
        {
            static _words =
            {
                go: ["I CAN SPELL!", "MOVE OVER!", "ALL MINE!"],
                deny: ["ARI-VEDERCI!", "YOU WANTED THAT?", "FINDERS KEEPERS!"],
                ouch: ["NOT THE FACE!", "I HATE BEES!", "GRRR!"],
                gulp: ["I WAS PUSHED!", "BAD WORM!"],
                choc: ["MMM... I MEAN, HELP!", "MY HAT SLIPPED!"],
                trick: ["UH-OH!", "WHO DID THAT?"],
                boo: ["MUMMY!", "WHICH WAY IS LEFT?"],
                tough: ["SORRY, YOUR MAJESTY!"],
            };
            var _key = "";
            if (_p.pid == 1) switch (_text)
            {
                case "GO!": _key = "go"; break;
                case "DENIED!": _key = "deny"; break;
                case "OUCH!": _key = "ouch"; break;
                case "GULP!": _key = "gulp"; break;
                case "CHOCO-DIPPED!": _key = "choc"; break;
                case "TRICK!": _key = "trick"; break;
                case "BOO! LEFT IS RIGHT!": _key = "boo"; break;
                case "SHE'S TOO TOUGH!": _key = "tough"; break;
            }
            if (_key != "") { var _list = _words[$ _key]; _text = _list[irandom(array_length(_list) - 1)]; _time = max(_time, 70); }
            word_tell(_p, _text, _col, _time);
        };

        // ---------- The map ----------

        /// Where snakes can stand: the platforms, without what is inside a block.
        cpu_segs = function()
        {
            var _segs = [];
            for (var _i = 0; _i < array_length(ledges); _i++)
            {
                var _l = ledges[_i], _parts = [[max(_l.x1 - 4, wall_l + 10), min(_l.x2 + 4, wall_r - 10)]];
                for (var _k = 0; _k < array_length(solids); _k++)
                {
                    var _s = solids[_k], _new = [];
                    if (_l.y <= _s.y1 + 1 || _l.y - 24 >= _s.y2) continue;
                    for (var _j = 0; _j < array_length(_parts); _j++)
                    {
                        var _q = _parts[_j];
                        if (_q[1] <= _s.x1 - 10 || _q[0] >= _s.x2 + 10) { array_push(_new, _q); continue; }
                        if (_s.x1 - 10 - _q[0] > 4) array_push(_new, [_q[0], _s.x1 - 10]);
                        if (_q[1] - _s.x2 - 10 > 4) array_push(_new, [_s.x2 + 10, _q[1]]);
                    }
                    _parts = _new;
                }
                for (var _j = 0; _j < array_length(_parts); _j++) array_push(_segs, { id: array_length(_segs), x1: _parts[_j][0], x2: _parts[_j][1], y: _l.y, end1: _parts[_j][0] == _l.x1 - 4, end2: _parts[_j][1] == _l.x2 + 4 });
            }
            return _segs;
        };

        /// The seg with a snake on it whose middle is at _x and whose feet are at _feet; undefined if there's none.
        cpu_seg = function(_x, _feet)
        {
            for (var _i = 0; _i < array_length(map.segs); _i++)
            {
                var _s = map.segs[_i];
                if (abs(_s.y - _feet) < 2 && _x > _s.x1 - 7 && _x < _s.x2 + 7) return _s;
            }
            return undefined;
        };

        /// Goes on with the map, for about _time microseconds.
        cpu_map_more = function(_time)
        {
            var _n = array_length(map.segs), _from = get_timer();
            while (map.at < _n * _n)
            {
                cpu_map_pair(map.segs[map.at div _n], map.segs[map.at mod _n]);
                map.at++;
                if (get_timer() - _from > _time) return;
            }
            map.done = true;
        };

        /// Finds the ways from seg _a to seg _b.
        cpu_map_pair = function(_a, _b)
        {
            var _rise = _a.y - _b.y, _gap = max(0, _b.x1 - _a.x2, _a.x1 - _b.x2);
            if (_a.id == _b.id || _rise > 134 || _gap > ((_rise > 0) ? 150 : 230)) return;
            var _wide = _b.x2 - _b.x1 > 30, _mid = (_b.x1 + _b.x2) / 2, _last = -1000;
            var _from = [_b.x1 - 26, _b.x1 + 14, _mid, _b.x2 - 14, _b.x2 + 26];
            for (var _i = 0; _i < 5; _i++)
            {
                var _x = clamp(_from[_i], min(_a.x1 + 3, _a.x2), max(_a.x2 - 3, _a.x1)), _aim = _wide ? clamp(_x, _b.x1 + 10, _b.x2 - 10) : _mid;
                if (abs(_x - _last) < 12) continue;
                _last = _x;
                var _r = cpu_try(_x, _a.y - 12, 0, true, 0, _aim, false, undefined, undefined, _b.y + 16);
                if (_r.seg != _b.id) continue;
                // (It has to work from a bit to either side, too.)
                if (cpu_try(_x - 5, _a.y - 12, 0, true, 0, _aim, false, undefined, undefined, _b.y + 16).seg != _b.id) continue;
                if (cpu_try(_x + 5, _a.y - 12, 0, true, 0, _aim, false, undefined, undefined, _b.y + 16).seg != _b.id) continue;
                cpu_link(_a, _b, _x, true, 0, _aim, _r.t);
            }
            if (_rise >= 0) return;
            for (var _out = -1; _out <= 1; _out += 2)
            {
                if (!((_out < 0) ? _a.end1 : _a.end2)) continue;
                var _x = (_out < 0) ? _a.x1 : _a.x2, _aim = _wide ? clamp(_x + _out * 24, _b.x1 + 10, _b.x2 - 10) : _mid;
                var _r = cpu_try(_x - _out * 8, _a.y - 12, _out * 2, false, _out, _aim, false, undefined, undefined, _b.y + 16);
                if (_r.seg != _b.id || cpu_try(_x - _out * 2, _a.y - 12, _out * 3.3, false, _out, _aim, false, undefined, undefined, _b.y + 16).seg != _b.id) continue;
                cpu_link(_a, _b, _x, false, _out, _aim, _r.t);
            }
        };

        cpu_link = function(_a, _b, _x, _jump, _out, _aim, _t)
        {
            array_push(map.links[_a.id], { id: map.count++, from: _a.id, to: _b.id, x: _x, jump: _jump, out: _out, aim: _aim, t: _t });
        };

        /// Which way to press to get from _x to _aim and stop there, at the speed _vx and up to _max.
        cpu_steer = function(_x, _vx, _aim, _max)
        {
            var _want = clamp((_aim - _x) * 0.13, -_max, _max) - _vx;
            return (abs(_want) < 0.25) ? 0 : sign(_want);
        };

        /// What comes of it if a snake on the ground at (_x, _y), at the speed _vx, jumps now (_jump), or runs on over the edge (_out: which way), and
        /// steers to _aim in the air. _fast: with the magic mushroom; _goal: { x, y } of a letter; _b: whose enemies to look out for
        /// (undefined: none); _low: how deep its feet can fall before it gives up.
        /// seg: where it lands (-1: nowhere), t: after how many steps, got: after how many it has the letter (0: not), hurt: if an enemy is in the way.
        cpu_try = function(_x, _y, _vx, _jump, _out, _aim, _fast, _goal = undefined, _b = undefined, _low = 100000)
        {
            var _r = { seg: -1, t: 0, got: 0, hurt: false };
            var _vy = _jump ? -11.4 : 0, _ground = true, _max = _fast ? 5.4 : 3.3, _acc = _fast ? 0.6 : 0.35, _start = _y + 12;
            for (var _k = 1; _k <= 110; _k++)
            {
                var _dir = (_ground && !_jump) ? _out : cpu_steer(_x, _vx, _aim, _max);
                if (_dir != 0) _vx = clamp(_vx + _dir * _acc * (_ground ? 1 : 0.7), -_max, _max);
                else if (_ground) _vx = approach(_vx, 0, 0.4);
                _vy = min(_vy + 0.45, 9);
                _x += _vx;
                if (_x < wall_l + 10 || _x > wall_r - 10) { _x = clamp(_x, wall_l + 10, wall_r - 10); _vx = 0; }
                var _wall = solid_at(_x, _y);
                if (!is_undefined(_wall)) { _x = (_x - _vx < (_wall.x1 + _wall.x2) / 2) ? _wall.x1 - 9 : _wall.x2 + 9; _vx = 0; }
                var _feet = _y + 12;
                _y += _vy;
                _ground = false;
                if (_vy >= 0)
                {
                    var _top = landing(_x, 9, _feet, _y + 12);
                    if (!is_undefined(_top))
                    {
                        _y = _top - 12;
                        _vy = 0;
                        _ground = true;
                        if (_jump || _top != _start)
                        {
                            var _seg = cpu_seg(_x, _top);
                            if (!is_undefined(_seg)) _r.seg = _seg.id;
                            _r.t = _k;
                        }
                    }
                }
                else
                {
                    _wall = solid_at(_x, _y);
                    if (!is_undefined(_wall)) { _y = _wall.y2 + 12; _vy = 0; }
                    if (_y - 14 < ceil_y) { _y = ceil_y + 14; _vy = max(_vy, 0); }
                }
                if (!is_undefined(_goal) && _r.got == 0 && abs(_goal.x - _x) < PICKUP_X - 2 && abs(_goal.y - _y) < PICKUP_Y - 4) _r.got = _k;
                if (!is_undefined(_b) && _k mod 2 == 0 && cpu_foe(_x, _y, _k)) _r.hurt = true;
                if (_r.t > 0 || (_vy > 0 && _y + 12 > _low) || (river > 0 && _y + 12 > floor_y + 1)) return _r;
            }
            return _r;
        };

        // ---------- What he sees ----------

        /// True if an enemy will be at (_x, _y) in _k steps, as far as he can tell.
        cpu_foe = function(_x, _y, _k)
        {
            for (var _i = 0; _i < array_length(bees); _i++) { var _e = bees[_i]; if (abs(_e.x + _e.vx * _k - _x) < 25 && abs(_e.y + _e.vy * _k - _y) < 26) return true; }
            for (var _i = 0; _i < array_length(ghosts); _i++) { var _e = ghosts[_i]; if (abs(_e.x + _e.vx * _k - _x) < 24 && abs(_e.y + _e.vy * _k - _y) < 26) return true; }
            for (var _i = 0; _i < array_length(honeys); _i++) { var _e = honeys[_i]; if (abs(_e.x + _e.vx * _k - _x) < 24 && abs(_e.y + _e.vy * _k + 0.15 * _k * _k - _y) < 25) return true; }
            if (river > 0 && worm.state != "down" && worm.state != "sink" && abs(_x - worm_x()) < 42 && _y > floor_y - 120 && (worm.state != "warn" || worm.t + _k > WORM_WARN - 8)) return true;
            return queen.state == "dash" && abs(queen.x + lengthdir_x(QUEEN_DASH_SPEED, queen.ang) * min(_k, QUEEN_DASH - queen.t) - _x) < 34 && abs(queen.y + lengthdir_y(QUEEN_DASH_SPEED, queen.ang) * min(_k, QUEEN_DASH - queen.t) - _y) < 34;
        };

        /// Goes through what is about. seen: { ref (the letter, pumpkin, flower or mushroom), kind, x, y (where it has to be touched), t (steps since
        /// it's there), react (steps until he sees it), want: "mine", "deny" or "no", ban (steps he leaves it alone), lick (if he'd use his tongue), ways }
        cpu_look = function(_p, _b)
        {
            for (var _i = array_length(_b.seen) - 1; _i >= 0; _i--)
            {
                var _s = _b.seen[_i], _gone = false;
                switch (_s.kind)
                {
                    case "letter": _gone = !array_contains(letters, _s.ref); break;
                    case "treat": _gone = _s.ref.open || !array_contains(treats, _s.ref); break;
                    case "flower": _gone = _s.ref.state != "stir"; break;
                    case "shroom": _gone = shroom != _s.ref; break;
                }
                if (_gone)
                {
                    if (!is_undefined(_b.goal) && _b.goal.rec == _s) { _b.goal = undefined; _b.think = min(_b.think, _b.skill.react / 3); }
                    array_delete(_b.seen, _i, 1);
                    continue;
                }
                _s.t++;
                if (_s.ban > 0) _s.ban--;
                if (_s.kind == "letter" && ((_s.want == "mine") ? letter_is_guessed(_p.got, _s.ref.ch) : (_s.want == "deny" && letter_is_guessed(snakes[1 - _p.pid].got, _s.ref.ch)))) _s.want = cpu_opinion(_p, _b, _s.ref.ch);
                // (A pumpkin's face flickered: does he see it? Each time he may.)
                if (_s.kind == "treat" && sly(_s.ref)) { if (!_s.flash) { _s.flash = true; if (random(1) < _b.skill.eyes) _s.want = "no"; } }
                else _s.flash = false;
            }
            for (var _i = 0; _i < array_length(letters); _i++) if (!cpu_knows(_b, letters[_i])) cpu_notice(_p, _b, letters[_i], "letter", letters[_i].hx, letters[_i].by, cpu_opinion(_p, _b, letters[_i].ch));
            for (var _i = 0; _i < array_length(treats); _i++) if (!treats[_i].open && !cpu_knows(_b, treats[_i])) cpu_notice(_p, _b, treats[_i], "treat", treats[_i].x, treats[_i].y - 18, "mine");
            for (var _i = 0; _i < array_length(flowers); _i++) if (flowers[_i].state == "stir" && !cpu_knows(_b, flowers[_i])) cpu_notice(_p, _b, flowers[_i], "flower", flowers[_i].x, flowers[_i].foot - 20, "mine");
            if (!is_undefined(shroom) && !cpu_knows(_b, shroom)) cpu_notice(_p, _b, shroom, "shroom", shroom.hx, shroom.hy - 12, "mine");
        };

        cpu_knows = function(_b, _ref)
        {
            for (var _i = 0; _i < array_length(_b.seen); _i++) if (_b.seen[_i].ref == _ref) return true;
            return false;
        };

        cpu_notice = function(_p, _b, _ref, _kind, _x, _y, _want)
        {
            // (What is right by him he sees sooner: the letter out of his own pumpkin.)
            var _near = (point_distance(_p.x, _p.y, _x, _y) < 130) ? 0.5 : 1;
            array_push(_b.seen, { ref: _ref, kind: _kind, x: _x, y: _y, t: 0, react: _b.skill.react * _near * random_range(0.6, 1.4), want: _want, ban: 0, lick: random(1) < _b.skill.tongue, flash: false, ways: cpu_ways(_x, _y, _kind) });
        };

        /// What he thinks of letter _ch: "mine" (he needs it), "deny" (only the rival does, and he'll take it from it) or "no".
        cpu_opinion = function(_p, _b, _ch)
        {
            var _other = snakes[1 - _p.pid];
            if (letter_is_guessed(_p.got, _ch)) return (!letter_is_guessed(_other.got, _ch) && word_has_letter(word, _ch) && random(1) < _b.skill.deny) ? "deny" : "no";
            if (string_pos(_ch, _b.wrong) > 0) return "no";
            if (letter_is_guessed(_other.got, _ch)) return "mine";
            return ((random(1) < _b.skill.wits) == word_has_letter(word, _ch)) ? "mine" : "no";
        };

        /// How something at (_x, _y) can be had: { seg, x (where to stand), how: "walk", "hop" or "lick" (with the tongue), long (only with the giant one), t }
        cpu_ways = function(_x, _y, _kind)
        {
            var _ways = [], _body = _kind == "letter" || _kind == "flower", _r = (_kind == "treat") ? 17 : 13;
            for (var _i = 0; _i < array_length(map.segs); _i++)
            {
                var _s = map.segs[_i], _up = _s.y - 12 - _y, _near = clamp(_x, _s.x1 + 2, _s.x2 - 2);
                if (_body && abs(_up) < 15 && abs(_near - _x) < 14) { array_push(_ways, { seg: _i, x: _near, how: "walk", long: false, t: 0 }); continue; }
                if (_body && _up >= 15 && _up < 150 && abs(_near - _x) < 60)
                {
                    var _t = cpu_try(_near, _s.y - 12, 0, true, 0, _x, false, { x: _x, y: _y });
                    if (_t.got > 0 && _t.seg >= 0) array_push(_ways, { seg: _i, x: _near, how: "hop", long: false, t: _t.got });
                }
                if (abs(_s.y - 6 - _y) >= _r) continue;
                for (var _side = -1; _side <= 1; _side += 2)
                {
                    // (Standing on that side of it.)
                    var _from = clamp(_x + _side * 62, _s.x1 + 2, _s.x2 - 2), _far = (_from - _x) * _side;
                    if (_far < 22 || _far > 17 + PEPPER_REACH - 6 || cpu_walled(_x, _from, _s.y - 6)) continue;
                    array_push(_ways, { seg: _i, x: _from, how: "lick", long: _far > 17 + WORD_TONGUE - 4, t: 10 });
                }
            }
            return _ways;
        };

        /// True if a block is between _x1 and _x2 at the height _y.
        cpu_walled = function(_x1, _x2, _y)
        {
            for (var _i = 0; _i < array_length(solids); _i++) if (_y > solids[_i].y1 && _y < solids[_i].y2 && min(_x1, _x2) < solids[_i].x2 && max(_x1, _x2) > solids[_i].x1) return true;
            return false;
        };

        // ---------- What he does ----------

        /// The keys snake _p presses in this step.
        cpu_decide = function(_p)
        {
            var _c = { left: false, right: false, jump_pressed: false, jump_held: true, tongue: false };
            if (phase != "go" || winner >= 0) return _c;
            var _b = minds[_p.pid], _sk = _b.skill;
            cpu_look(_p, _b);
            if (--_b.mind_t <= 0) { _b.mind_t = irandom_range(60, 130); _b.minding = random(1) < _sk.dodge; }
            if (_b.lick_t > 0) _b.lick_t--;
            if (_p.out_t > 0) { _b.goal = undefined; _b.aim = undefined; _b.think = _sk.react / 2; return _c; }
            if (_p.honey_t > 0) { _c.jump_pressed = t mod _sk.tap == 0; return _c; }

            if (--_b.think <= 0 && _p.ground) { _b.think = _sk.think + irandom(4); cpu_plan(_p, _b); }
            var _dir = cpu_go(_p, _b, _c);
            // (On the ground he stops by letting go, without looking back.)
            if (_p.ground && !_c.jump_pressed && _dir * _p.vx < -0.4) _dir = 0;
            if (_b.minding) _dir = cpu_guard(_p, _b, _c, _dir);
            if (_p.tongue_t == 0 && !_c.tongue && _b.lick_t <= 0) cpu_lick(_p, _b, _c);
            // (A ghost swapped his left and right: after a while he knows it.)
            if (_p.swap_t > 0) { if (++_b.swapped > _sk.confuse) _dir = -_dir; } else _b.swapped = 0;
            _c.left = _dir < 0;
            _c.right = _dir > 0;
            return _c;
        };

        /// Finds out how long it takes to every seg from where snake _p stands: map.dist, .come (the x it gets there at) and .via (the last link).
        cpu_reach = function(_p, _b, _seg)
        {
            var _n = array_length(map.segs), _done = array_create(_n, false);
            map.dist = array_create(_n, 100000);
            map.come = array_create(_n, 0);
            map.via = array_create(_n, undefined);
            map.dist[_seg.id] = 0;
            map.come[_seg.id] = _p.x;
            repeat (_n)
            {
                var _at = -1, _least = 100000;
                for (var _i = 0; _i < _n; _i++) if (!_done[_i] && map.dist[_i] < _least) { _least = map.dist[_i]; _at = _i; }
                if (_at < 0) return;
                _done[_at] = true;
                var _links = map.links[_at];
                for (var _i = 0; _i < array_length(_links); _i++)
                {
                    var _l = _links[_i], _d = _least + abs(_l.x - map.come[_at]) / 3.3 + _l.t + 5;
                    if (_d >= map.dist[_l.to] || (_b.bad[$ string(_l.id)] ?? 0) > t) continue;
                    map.dist[_l.to] = _d;
                    map.come[_l.to] = _l.aim;
                    map.via[_l.to] = _l;
                }
            }
        };

        /// Decides what snake _p goes for, and how.
        cpu_plan = function(_p, _b)
        {
            var _seg = cpu_seg(_p.x, _p.y + 12), _sk = _b.skill, _other = snakes[1 - _p.pid];
            if (is_undefined(_seg)) return;
            cpu_reach(_p, _b, _seg);
            var _best = undefined, _least = 100000;
            for (var _i = 0; _i < array_length(_b.seen); _i++)
            {
                var _s = _b.seen[_i];
                if (_s.want == "no" || _s.ban > 0 || _s.t < _s.react || (_s.kind == "letter" && _s.ref.by_pid >= 0)) continue;
                var _more = 0;
                switch (_s.kind)
                {
                    case "letter": _more = (_s.want == "deny") ? 90 : 0; break;
                    case "treat": _more = 40; break;
                    case "flower": _more = 60; break;
                    case "shroom": if (_p.fast_t + _p.long_t > 100) continue; _more = 90; break;
                }
                if (queen.state != "away" && point_distance(queen.x, queen.y, _s.x, _s.y) < 170) _more += 100 * _sk.dodge;
                for (var _k = 0; _k < array_length(_s.ways); _k++)
                {
                    var _w = _s.ways[_k];
                    if (map.dist[_w.seg] >= 100000 || (_w.long && _p.long_t < 60)) continue;
                    var _t = map.dist[_w.seg] + abs(map.come[_w.seg] - _w.x) / 3.3 + _w.t;
                    if (_s.kind == "letter" && _t > level.life - _s.ref.age) continue;
                    if (_w.long && map.dist[_w.seg] + 30 > _p.long_t) continue;
                    // (The rival will have it sooner.)
                    if (point_distance(_other.x, _other.y, _s.x, _s.y) / 2.6 < _t - 30) _t += 110 * _sk.wise;
                    // (Not to and fro: rather what he was after already.)
                    if (!is_undefined(_b.goal) && _b.goal.rec == _s) _t -= 45;
                    if (_t + _more < _least) { _least = _t + _more; _best = { rec: _s, way: _w }; }
                }
            }
            if (is_undefined(_best))
            {
                // Nothing for him: a stroll to somewhere, and the best ones rather to the middle.
                if (!is_undefined(_b.goal) && is_undefined(_b.goal.rec)) _best = _b.goal;
                else
                {
                    var _from = 100000;
                    repeat (6)
                    {
                        var _s = map.segs[irandom(array_length(map.segs) - 1)], _d = map.dist[_s.id];
                        if (_d < 30 || _d > 260) continue;
                        var _off = abs((_s.x1 + _s.x2) / 2 - view_w / 2) * _sk.wise + random(200);
                        if (_off < _from) { _from = _off; _best = { rec: undefined, way: { seg: _s.id, x: random_range(_s.x1 + 2, _s.x2 - 2), how: "walk", long: false, t: 0 } }; }
                    }
                    if (is_undefined(_best)) { _b.goal = undefined; return; }
                }
                if (map.dist[_best.way.seg] >= 100000) { _b.goal = undefined; return; }
            }
            if (is_undefined(_b.goal) || _b.goal.way != _best.way) { _b.fail = 0; _b.still = 0; _b.wait = 0; }
            _b.goal = _best;
            _b.path = [];
            _b.at = 0;
            for (var _i = _best.way.seg; _i != _seg.id; _i = map.via[_i].from) array_insert(_b.path, 0, map.via[_i]);
        };

        /// Snake _p goes on with its plan. Returns which way it presses.
        cpu_go = function(_p, _b, _c)
        {
            var _sk = _b.skill, _fast = _p.fast_t > 0, _max = _fast ? 5.4 : 3.3;
            if (!_p.ground) return cpu_steer(_p.x, _p.vx, _b.aim ?? _p.x, _max);
            _b.aim = undefined;
            if (_b.rest > 0) { _b.rest--; return 0; }
            if (is_undefined(_b.goal)) return 0;
            var _seg = cpu_seg(_p.x, _p.y + 12), _way = _b.goal.way, _rec = _b.goal.rec;
            if (is_undefined(_seg)) { _b.aim = _p.x; return sign(view_w / 2 - _p.x); }

            // On the way: the next jump, or over the edge.
            if (_b.at < array_length(_b.path) && _seg.id == _b.path[_b.at].to) { _b.at++; _b.still = 0; _b.fail = 0; _b.wait = 0; }
            if (_b.at < array_length(_b.path))
            {
                var _l = _b.path[_b.at], _off = abs(_l.x - _p.x);
                if (_seg.id != _l.from) { _b.think = 0; return 0; }
                if (!_l.jump)
                {
                    if (_off > 16) return cpu_steer(_p.x, _p.vx, _l.x + _l.out * 30, _max);
                    if (_b.minding && _b.wait < 70 && abs(_p.vx) < 1 && cpu_try(_p.x, _p.y, _p.vx, false, _l.out, _l.aim, _fast, undefined, _b).hurt) { _b.wait++; return 0; }
                    _b.aim = _l.aim;
                    return _l.out;
                }
                var _there = _off < 6 && abs(_p.vx) < 1;
                if (_there) _b.still++;
                if ((_there && _b.still > _sk.settle) || (_sk.settle < 10 && _off < 60 && t mod 2 == 0))
                {
                    var _r = cpu_try(_p.x, _p.y, _p.vx, true, 0, _l.aim, _fast, undefined, _b.minding ? _b : undefined);
                    if (_r.seg == _l.to && (!_r.hurt || _b.wait > 70)) return cpu_jump(_p, _b, _c, _l.aim, _max);
                    if (_there)
                    {
                        if (_r.hurt) _b.wait++;
                        else if (++_b.fail > 15) { _b.bad[$ string(_l.id)] = t + 400; _b.fail = 0; _b.think = 0; }
                    }
                }
                return cpu_steer(_p.x, _p.vx, _l.x, _max);
            }

            // There.
            if (_seg.id != _way.seg) { _b.think = 0; return 0; }
            var _off = abs(_way.x - _p.x), _there = _off < 6 && abs(_p.vx) < 1;
            if (is_undefined(_rec))
            {
                if (_there) { _b.goal = undefined; _b.rest = irandom_range(20, 50) + irandom(_sk.react); }
                return cpu_steer(_p.x, _p.vx, _way.x, _max);
            }
            // (Something is wrong: something else, for a while.)
            if (_there && _rec.kind != "flower" && ++_b.fail > 50 + _sk.settle) { _b.fail = 0; _rec.ban = 200; _b.goal = undefined; _b.think = 0; return 0; }
            if (_way.how == "lick")
            {
                if (_rec.kind == "flower" || !_there || _p.tongue_t > 0) return cpu_steer(_p.x, _p.vx, _way.x, _max);
                var _face = sign(_rec.x - _p.x);
                if (_p.facing != _face) return _face;
                if (++_b.still > _sk.settle && cpu_ripe(_rec)) { _c.tongue = true; _b.still = 0; }
                return 0;
            }
            if (_way.how == "hop" && _rec.kind == "letter" && _off < 50 && (_there || t mod 2 == 0))
            {
                if (_there) _b.still++;
                if (_there ? _b.still > _sk.settle : _sk.settle < 10)
                {
                    var _r = cpu_try(_p.x, _p.y, _p.vx, true, 0, _rec.x, _fast, _rec, _b.minding ? _b : undefined);
                    if (_r.got > 0 && _r.seg >= 0 && _rec.ref.age + _r.got > WORD_POP && (!_r.hurt || _b.wait > 70)) return cpu_jump(_p, _b, _c, _rec.x, _max);
                    if (_r.hurt) { _b.wait++; _b.fail = 0; }
                }
            }
            return cpu_steer(_p.x, _p.vx, _way.x, _max);
        };

        cpu_jump = function(_p, _b, _c, _aim, _max)
        {
            _c.jump_pressed = true;
            _b.aim = _aim;
            _b.still = 0;
            _b.wait = 0;
            return cpu_steer(_p.x, _p.vx, _aim, _max);
        };

        /// True if what he saw there (_rec) can be taken already.
        cpu_ripe = function(_rec)
        {
            return _rec.kind == "shroom" || ((_rec.kind == "letter") ? _rec.ref.age >= WORD_POP : _rec.ref.t >= WORD_POP);
        };

        /// His tongue, if something he wants is in its reach.
        cpu_lick = function(_p, _b, _c)
        {
            var _mx = mouth_x(_p), _my = _p.y + 6 + (_p.ground ? 0 : _p.vy * 4), _reach = (_p.long_t > 0) ? PEPPER_REACH : WORD_TONGUE;
            for (var _i = 0; _i < array_length(_b.seen); _i++)
            {
                var _s = _b.seen[_i];
                if (!_s.lick || _s.want == "no" || _s.kind == "flower" || _s.t < _s.react || !cpu_ripe(_s) || (_s.kind == "letter" && _s.ref.by_pid >= 0)) continue;
                var _far = (_s.x - _mx) * _p.facing;
                if (_far < 0 || _far > _reach || abs(_s.y - _my) > ((_s.kind == "treat") ? 15 : 11) || cpu_walled(_mx, _s.x, _p.y + 6)) continue;
                _c.tongue = true;
                _b.lick_t = 40;
                return;
            }
        };

        /// What he does about his enemies, when he minds them. _dir: which way he wanted to press; returns which way he does.
        cpu_guard = function(_p, _b, _c, _dir)
        {
            // A bee or a ghost: the tongue, if it's at its height, or out of its way.
            var _list = (array_length(ghosts) > 0) ? ghosts : bees, _ghosts = array_length(ghosts) > 0;
            if (can_sting(_p)) for (var _i = 0; _i < array_length(_list); _i++)
            {
                var _e = _list[_i], _dx = _e.x + _e.vx * 5 - _p.x, _dy = _e.y + _e.vy * 5 - _p.y - (_p.ground ? 0 : _p.vy * 5);
                if ((_ghosts && _e.t < 24) || abs(_dx) > 125 || abs(_dy) > 90) continue;
                if (_p.tongue_t == 0 && abs(_dy - 6) < 15 && abs(_dx) > 12 && abs(_dx) < 112 && !cpu_walled(_p.x, _e.x, _p.y + 6))
                {
                    if (_p.facing == sign(_dx)) { _c.tongue = true; return _dir; }
                    if (_p.ground && !_c.jump_pressed) return sign(_dx);
                }
                if (!_p.ground || _c.jump_pressed || point_distance(0, 0, _dx, _dy) > 62) continue;
                var _away = (_dx == 0) ? _p.facing : -sign(_dx), _seg = cpu_seg(_p.x, _p.y + 12);
                // (Not into the river, nor against a wall: then the other way.)
                if (!is_undefined(_seg) && ((_away < 0) ? _p.x - _seg.x1 : _seg.x2 - _p.x) < 20 && (river > 0 || !((_away < 0) ? _seg.end1 : _seg.end2))) _away = -_away;
                _b.aim = _p.x + _away * 40;
                return _away;
            }
            // Snow-honey on its way to him.
            if (_p.ground && !_c.jump_pressed && can_stick(_p)) for (var _i = 0; _i < array_length(honeys); _i++)
            {
                var _h = honeys[_i];
                if (_h.age < _b.skill.react / 3) continue;
                for (var _k = 2; _k < 40; _k += 2)
                {
                    var _hx = _h.x + _h.vx * _k, _hy = _h.y + _h.vy * _k + 0.15 * _k * _k;
                    if (abs(_hx - _p.x - _p.vx * _k) > 26 || abs(_hy - _p.y) > 26) continue;
                    _b.aim = _p.x;
                    if (abs(_p.vx) > 1.5) return -sign(_p.vx);
                    return (_hx > _p.x) ? -1 : 1;
                }
            }
            // The Queen Bee rears back: he jumps as she darts.
            if (queen.state == "aim" && queen.target == _p.pid && queen.t > QUEEN_AIM - 5 && _p.ground && !_c.jump_pressed && can_sting(_p) && river == 0)
            {
                _c.jump_pressed = true;
                _b.aim = _p.x + ((queen.x < _p.x) ? -70 : 70);
                return sign(_b.aim - _p.x);
            }
            return _dir;
        };

        // (The map, if this level wasn't played against him before.)
        if (is_undefined(map))
        {
            map = { segs: cpu_segs(), links: [], at: 0, count: 0, done: false, dist: [], come: [], via: [] };
            for (var _i = 0; _i < array_length(map.segs); _i++) array_push(map.links, []);
            _maps[$ string(level_at)] = map;
        }
    }
}
