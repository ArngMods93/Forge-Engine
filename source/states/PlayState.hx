package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/**
 * Acá va a vivir el gameplay real: notas, charts, timing windows,
 * el HUD de salud/score, la lógica del "botplay", etc.
 *
 * De momento es un placeholder pa' confirmar que el switch de estados
 * funciona. Próximos pasos lógicos:
 *   - Sistema de carga de charts (json)
 *   - Spawneo y scroll de notas
 *   - Sistema de input + hit windows (sick/good/bad/shit)
 *   - Sistema de salud / game over
 */
class PlayState extends FlxState
{
	override public function create():Void
	{
		super.create();

		FlxG.cameras.bgColor = FlxColor.fromRGB(20, 20, 30);

		var text:FlxText = new FlxText(0, 200, FlxG.width, "PLAYSTATE (placeholder)");
		text.setFormat(null, 32, FlxColor.WHITE, "center");
		add(text);

		var hint:FlxText = new FlxText(0, 250, FlxG.width, "ESC para volver al menú");
		hint.setFormat(null, 16, FlxColor.GRAY, "center");
		add(hint);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.ESCAPE)
		{
			FlxG.switchState(new MenuState());
		}
	}
}
