package;

import flixel.FlxGame;
import openfl.display.Sprite;
import openfl.display.StageScaleMode;
import states.TitleState;
import debug.FPSCounter;

/**
 * Entry point for Forge Engine.
 * Boots into the title screen. Gameplay is entered through the menu flow.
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

		addChild(new FlxGame(1280, 720, TitleState, 60, 60, true));

		#if debug
		addChild(new FPSCounter(10, 10, 0xFFFFFF));
		#end
	}
}
