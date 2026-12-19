/// The ivy hangs from (x, y); shaking while it's coiled to lash; swung up to one side, out of
/// the way, after a tongue swipes it (it swings out fast and drifts back down at the end).
var _f = floor(image_index);
var _shake = (_f == 2) ? sin(obj_game.frame * 1.9) * 1.2 : 0;
var _angle = sin((obj_game.frame + t) * 0.03) * ((_f <= 1) ? 3 : 0);
if (state == "swiped")
{
    var _age = swipe_time - timer;
    var _out = min(1, _age / 6) * min(1, timer / 24);
    _angle = swipe_dir * 75 * _out + sin(obj_game.frame * 0.2) * 3 * _out;
}
draw_sprite_ext(sprite_index, _f, x + _shake, y, facing, 1, _angle, c_white, 1);
