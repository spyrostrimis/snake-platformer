/// SIR MELTSALOT, a giant and very grumpy snowman who guards the present up in the clouds.
///   Hops after the snakes; lands with a thud.
///   Throw: lobs snowballs. Nose: aims his carrot and fires it.
///   Roll: curls into a snowball (don't touch!) and rolls across the arena and back, until he hits
///         the far edge again and sits there dizzy: safe to touch, the best time to hit him.
///   Angry (half his health): faster, and icicles rain when he crashes.
/// He melts a little with every hit: smaller, but quicker. He isn't placed in the room (see
/// xmas_level_made) and holds no letter: beating him is only for the present.
event_inherited();
boss_name = "SIR MELTSALOT";
hp_max = 10;
hp = hp_max;
attack_states = ["roll", "nose", "throw"];
points = 20000;
facing = -1;
state = "hop";          // hop | throw | nose | roll | dizzy
timer = 90;
last_hp = hp;
size = 1;               // how much of him is left
shots = 0;
bounces = 0;
turn = 0;               // his attacks take turns, starting anywhere
roll_a = 0;             // how far round he has rolled
alone_t = 0;            // steps with no snake in the arena
quote = "";
quote_t = 0;
hw = 44;
hh = 80;
turn = irandom(2);

speak = function(_lines) { quote = _lines[irandom(array_length(_lines) - 1)]; quote_t = 110; };

/// His size in the state he's in, feet kept on the ground.
fit = function()
{
    var _foot = y + hh;
    hw = ((state == "roll") ? 38 : 44) * size;
    hh = ((state == "roll") ? 40 : 80) * size;
    y = _foot - hh;
};

/// Rolling: landing on him hurts. Dizzy: touching him doesn't.
spiky_back = function() { return state == "roll"; };
touch_safe = function(_p = noone) { return state == "dizzy" || !active; };

base_kill = kill;
kill = function(_dmg = 1, _by = noone)
{
    var _g = obj_game;
    if (active && state == "roll")
    {
        if (_g.frame mod 6 == 0) { _g.play_sfx(_g.sfx.clank); _g.burst(x, y, c_white, 6); }
        return;
    }
    if (active && hurt_t == 0 && hp - _dmg <= 0)
    {
        // Beaten: he bursts into snow, and what's left of him is a friendly little snowman.
        hit_landed = true;
        hp = 0;
        _g.burst(x, y, c_white, 60);
        _g.burst(x, y - 30, make_colour_rgb(170, 220, 255), 40);
        part_particles_create(_g.ps, x, y, _g.pt_dust, 24);
        _g.shake(18);
        _g.add_score(points, x, y - 50, stats_of(_by));
        _g.play_sfx(_g.sfx.boss_win);
        _g.play_music(_g.lvl.music);
        _g.clear_messages();
        _g.say("SIR MELTSALOT MELTED! OPEN THE PRESENT!", 200);
        with (obj_xmas_present) locked = false;
        with (obj_hazard) instance_destroy();
        xmas_make(x, y + hh + 1, obj_xmas_talker, { sprite_index: spr_xmas_snowman, reach: 170,
            lines: ["I FEEL SO LIGHT!", "NO HARD FEELINGS? JUST SOFT SNOW!", "GO ON, OPEN IT!", "HAS ANYONE SEEN MY NOSE?"] });
        instance_destroy();
        return;
    }
    base_kill(_dmg, _by);
};
