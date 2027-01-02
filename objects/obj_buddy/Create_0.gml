/// The partner, one player only (see scr_buddy): the other snake, delivered in a crate at a
/// combo spot. obj_crate sets spot (the obj_combo_spot) and skin_id (which snake it is).
/// It has the snake's own variables (snake_looks_init, so it's drawn with the snake's own Draw
/// event and the SNUG-ATTACK / SLINGSHOT code treats it as the other snake) and plays its half
/// by itself.
var _g = obj_game;
skin = _g.snakes[skin_id];
owner = _g.pl[0].inst;      // the player's snake
stats = _g.pl[0];           // what it scores and collects goes to the player
pid = -1;
remote = false;
snake_looks_init();         // everything the snake's Draw event needs, and the body (see scr_util)
hw = 10;
hh = 12;
vy = -6;                    // it pops out of the crate
facing = (instance_exists(owner) && owner.x < x) ? -1 : 1;
hit_wall = 0;
hit_ceiling = false;
drop_through = false;
tongue_t = 0;
image_index = 0;
honey_cd = 0;               // (never stuck in honey, never boss-bounced)
boss_safe = noone;
boss_safe_t = 0;
reset_body();               // (again: it may face the other way)

// Its part of the move: Peto is the bow (SLINGSHOT) or the ball (SNUG-ATTACK); Sockee is the
// arrow or the C. Where it waits: the C and the bow on the spot; the arrow on the target's
// side of the player's bow (the shot goes back the way it came in); the ball on the far side of the player's C.
var _green = skin.boost == "up";
role = (spot.type == "sling") ? (_green ? "bow" : "arrow") : (_green ? "ball" : "catch");
home_x = spot.x;
if (role == "arrow") home_x = spot.x + spot.dir * 70;
if (role == "ball") home_x = spot.x + spot.dir * 150;
home_y = spot.y - hh;
mode = "pop";               // pop | ready | thrown | task | leave
mode_t = 0;
aim = undefined;            // the bow: { elev, lv, draw }
dash = false;               // the arrow: dashing into the player's bow
dash_t = 0;
rolling = false;            // the ball: rolling into the player's C
shot_check = 0;             // the arrow: when to check again that a shot from the player's bow works
shot_ok = true;
explain_frame = 0;

/// Smashes a cracked block or a speed block (the flung ball; see snug_smash_ahead).
smash = function(_tx, _ty) { obj_game.smash_tile(_tx, _ty, stats); };

/// Falls and moves against the tiles; out of the level, it pops back to its place.
physics = function()
{
    vy = min(vy + 0.45, 9);
    entity_move();
    if (y > obj_game.lvl_h * TILE + 40) poof_home();
};

/// Walks towards x _tx at speed _sp (hopping up a step in the way). True once it's there.
walk_to = function(_tx, _sp)
{
    var _d = _tx - x;
    if (abs(_d) <= _sp) { vx = 0; physics(); return true; }
    vx = sign(_d) * _sp;
    facing = sign(_d);
    physics();
    if (hit_wall != 0 && on_ground) vy = -11.4;
    return false;
};

/// Says _bubble over its head, and the lines _hud (what to do, with the keys) on the screen,
/// straight away (messages waiting before them are dropped).
speak = function(_bubble, _hud)
{
    talk = _bubble;
    talk_t = 300;
    explain_frame = obj_game.frame + 1200;
    obj_game.clear_messages();
    for (var _k = 0; _k < array_length(_hud); _k++) obj_game.say(((_k == 0) ? skin.name + ": " : "") + _hud[_k], 200);
};

/// What the player has to do for this move.
explain = function()
{
    var _roll = act_text("p1", "roll"), _tongue = act_text("p1", "tongue");
    var _ball = touch_hint("HOLD " + _roll + " TO ROLL.", "DOUBLE TAP THE STICK TO ROLL."), _both = touch_hint("HOLD " + _roll + " + " + _tongue, "DOUBLE TAP THE STICK, HOLD TONGUE");
    var _what = (spot.goal == "gem") ? "A SUPER GEM'S IN THERE!" : ((spot.goal == "switch") ? "THE SWITCH IS IN THERE!" : "LET'S TAKE THAT BOSS DOWN!");
    if (spot.goal == "gem" && spot.type == "sling") _what = "A SUPER GEM'S UP THERE!";
    if (spot.goal == "switch" && spot.type == "sling") _what = "THERE'S A SWITCH UP THERE!";
    if (spot.goal == "spring") _what = "THERE'S A SPRING UP THERE TO KICK DOWN!";
    switch (role)
    {
        case "bow":   speak("ROLL INTO ME!", [_what, "I'M THE BOW: ROLL INTO MY STRING!", _ball + " LET'S SHOOT YOU!"]); break;
        case "arrow": speak("BE MY BOW!", [_what, "BE MY BOW: " + _both, "I'LL JUMP IN. LET GO TO SHOOT ME!"]); break;
        case "catch": speak("ROLL INTO ME!", [_what, "I'LL CURL UP: ROLL INTO ME FROM THAT SIDE", _ball + " I'LL FLING YOU!"]); break;
        case "ball":  speak("HOLD RUN AND WAIT FOR ME!", [_what, "STAND ON THE MARK: " + _both, "WAIT FOR ME: I'LL ROLL INTO YOU!"]); break;
    }
};

/// Pops back to its place (a missed throw, or it fell): a puff here and there.
poof_home = function()
{
    var _g = obj_game;
    _g.burst(x, y, skin.colour, 10);
    x = home_x;
    y = home_y;
    vx = 0;
    vy = 0;
    ball = false;
    boost_t = 0;
    dash = false;
    rolling = false;
    snug = "";
    snug_t = 0;
    sling = "";
    sling_t = 0;
    sling_draw = 0;
    reset_body();
    _g.burst(x, y, skin.colour, 10);
    _g.play_sfx(_g.sfx.pop);
    if (_g.buddy_focus == id) _g.buddy_focus = noone;
    mode = "ready";
    mode_t = 0;
};

/// The job is done: goodbye.
leave = function()
{
    mode = "leave";
    mode_t = 0;
    vx = 0;
    ball = false;
    boost_t = 0;
    snug = "";
    sling = "";
    reset_body();
    talk = "GREAT TEAMWORK! SEE YOU!";
    talk_t = 90;
};
