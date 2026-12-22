/// An ember flower of Emberbloom Fields: a lovely pink flower, swaying and smiling. She minds
/// being rushed: inside her trigger zone, every step towards her (or a jump down at her) makes
/// her angrier, faster the faster it comes; standing still or backing off calms her. Angry, she
/// goes red and shakes (stop now and she lets it go), then throws pollen out to both sides and up
/// overhead. Walk up a few steps at a time and she stays calm: then she's safe to touch, and the
/// tongue, a boost or a stomp gets her. Pollen hits a rolling or boosting snake too.
///
/// To tune her, in GameMaker:
///   Trigger zone   the yellow obj_zone_trigger over her in the Room Editor (layer Markers).
///   Collision box  spr_eflower's Collision Mask in the Sprite Editor; spr_pollen's for the pollen.
///   The rest       the Settings below (or, for one flower, her Creation Code in the room).
///
/// Frames: swaying (two), angry, throwing (the art faces right). image_index also carries her
/// anger, for the joiner's PC online: frame + 4 * (anger in twentieths).
event_inherited();

// ---------- Settings (times in frames, 60 a second; speeds in pixels a frame) ----------
setting("anger_time", 24);      // walking at her this long makes her angry
setting("calm_time", 40);       // standing still this long calms her right down
setting("warn_time", 30);       // how long she shakes before she throws (rushing her cuts it short)
setting("rest_time", 40);       // from one throw to the next warning
setting("side_n", 2);           // grains of pollen to each side
setting("side_speed", 3);
setting("up_n", 3);             // grains of pollen upwards
setting("up_speed", 6);

// Her box: her sprite's Collision Mask, her roots on the floor (26 below where the room has her).
// x, y become the box's middle; art_dx, art_dy lead from there to the sprite's origin.
var _m = mask_box(spr_eflower);
hw = _m.hw;
hh = _m.hh;
art_dx = -_m.dx;
art_dy = -_m.dy;
setting("trigger", [x - 256, y - 134, x + 256, y + 58]);    // (no zone in the room: this one)
x += _m.dx;
y += 26 + _m.dy;
net_tx = x;
net_ty = y;
points = 400;
image_speed = 0;
state = "calm";         // calm | angry | throw | cool
timer = 0;
anger = 0;              // 0 (calm) to 1 (she's had enough)
sway = random(100);
pose = function() { return floor(image_index) mod 4; };
anger_shown = function() { return (floor(image_index) div 4) / 20; };
/// Calm, brushing past her is safe (but she can be hit).
gentle = function() { return pose() <= 1; };

/// How fast snake _p is coming at her, in pixels a step (0 or less: still, or going away).
closing_speed = function(_p)
{
    var _d = max(1, point_distance(_p.x, _p.y, x, y));
    var _pvy = _p.on_ground ? 0 : _p.vy;
    return (_p.vx * (x - _p.x) + _pvy * (y - _p.y)) / _d;
};

/// One grain of pollen, thrown at speed _vx, _vy.
throw_pollen = function(_vx, _vy, _grav)
{
    var _h = instance_create_layer(x + art_dx, y + art_dy - 38, "Instances", obj_hazard);
    _h.sprite_index = spr_pollen;
    _h.vx = _vx;
    _h.vy = _vy;
    _h.grav = _grav;
    _h.life = 200;
    _h.net_id = obj_game.net_next_id++;
};
