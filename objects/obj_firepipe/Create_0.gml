/// A fire pipe set in the canyon rock. Every few seconds it sputters (sparks: the warning),
/// then breathes a jet of fire straight out, len tiles long, for a moment. The level sets dir
/// (the way it points: 1 right, -1 left), len and phase (when in the cycle it starts). It runs
/// on the game's clock, so online both PCs see it the same, and the fire hurts each PC's
/// own snake.
image_speed = 0;
period = 200;
#macro PIPE_WARN 40
#macro PIPE_FIRE 70
