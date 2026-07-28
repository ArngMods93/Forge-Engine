package;

import flixel.FlxGame;
import openfl.display.Sprite;
import openfl.display.StageScaleMode;
import states.PlayState;
import debug.FPSCounter;

/**
 * Entry point for Forge Engine.
 * Boots straight into PlayState — no menus, no week select, just charts
 * and songs running. That's all we're building toward right now.
 */
class Main extends Sprite
{
	public function new()
	{
		super();

		if (stage != null)
		{
			stage.scaleMode = StageScaleMode.NO_SCALE;
		}

		addChild(new FlxGame(1280, 720, PlayState, 60, 60, true));

		#if debug
		addChild(new FPSCounter(10, 10, 0xFFFFFF));
		#end
	}
}
