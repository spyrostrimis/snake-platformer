/// QUEEN CROAKELLA, the frog queen, at the end of the swamps: a giant frog in a princess crown
/// and a pink bra, very pleased with herself. She leaps at the snakes and lands with a thump
/// that shakes the swamp, and nothing hurts her: stomps, boosts and tongues bounce off. But
/// mosquitoes keep buzzing in, chasing the snakes, and she can't resist them: when one comes
/// near she forgets the snakes and licks it up, and while her mouth is open a snake's tongue
/// can hurt her (only the tongue). Lead the mosquitoes to her!
/// Frames: sitting, crouching, in the air, landing, licking, hurt. The art is drawn at 0.8 scale.
event_inherited();
boss_name = "QUEEN CROAKELLA";
hw = 60;
hh = 64;                // (her body: her eyes and crown stick up above it)
hp_max = 6;
hp = hp_max;
attack_states = ["crouch", "jump", "land"];   // special moves: they hurt even in its safe time
points = 70000;
state = "sit";          // sit | crouch | jump | land | lick | hurt
timer = 80;
fly_cd = 90;            // frames until the next mosquito buzzes in
last_hp = hp;
snack = noone;
ready = false;
ground_y = y + hh;
art_scale = 0.8;
told = false;

/// Licking a mosquito (her mouth open): the only time she can be hurt, and she pays the snakes
/// no attention, so touching her is safe. Only uses image_index, so both PCs agree.
/// Her pond-side runs out to the end of the level (past the door): a snake anywhere on it,
/// about level with her, is in her fight (none can hide in the far corner).
snake_in_arena = function(_p)
{
    return instance_exists(_p) && !_p.hidden && _p.x > arena_x1 - 16 && abs(_p.y - y) < 240;
};

licking = function() { return floor(image_index) == 4; };
touch_safe = function(_p = noone) { return licking(); };

/// Where her mouth is (her tongue comes from here).
mouth_y = function() { return y + hh - 109; };

/// Only a snake's tongue, and only while she's licking, hurts her. Anything else bounces off.
/// (A hit from the other PC has been checked there already.) The last hit: she's on the ground,
/// so her letter is in reach.
base_kill = kill;
kill = function(_dmg = 1, _by = noone)
{
    var _ok = licking() && _by != noone && instance_exists(_by) && _by.object_index == obj_player
              && (_by.remote || (_by.tongue_t > 0 && _by.tongue_t <= 11));
    if (!_ok)
    {
        clank();
        if (!variable_global_exists("croak_told") && active)
        {
            global.croak_told = true;
            obj_game.say_here("SHE'S TOO TOUGH! LEAD A MOSQUITO TO HER, THEN TONGUE HER WHILE SHE EATS", 220);
        }
        return;
    }
    if (active && hurt_t == 0 && hp - _dmg <= 0 && obj_game.net_mode != "client") y = ground_y - 40;
    base_kill(_dmg, _by);
};
