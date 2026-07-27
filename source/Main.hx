package;

import flixel.FlxGame;
import openfl.display.Sprite;
import openfl.display.StageScaleMode;
import states.MenuState;

/**
 * Punto de entrada de Forge Engine.
 * Configura la ventana base y arranca en el MenuState.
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

		addChild(new FlxGame(1280, 720, MenuState, 1, 60, 60, true));
	}
}
