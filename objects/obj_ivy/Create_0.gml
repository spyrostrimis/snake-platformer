/// A slapping ivy, hanging from an overhang in the swamps. It sways; when a snake comes under or
/// beside it, it coils back (the warning) and lashes out, slapping the snake away. It can't be
/// beaten: wait for the lash, then go. Each PC runs its own ivy (it's scenery, not a creature):
/// the lash only hurts that PC's snakes.
/// Frames: swaying (two), coiled back, lashing (the art lashes right).
image_speed = 0;
state = "sway";         // sway | coil | lash | rest
timer = 0;
t = irandom(60);
facing = 1;
lash_t = 0;
