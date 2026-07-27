package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/**
 * Menú principal. Placeholder por ahora: solo muestra el nombre
 * del engine y un texto de "presioná algo para jugar".
 * Acá después va la lógica real de selección de semana / freeplay.
 */
class MenuState extends FlxState
{
	override public function create():Void
	{
		super.create();

		FlxG.cameras.bgColor = FlxColor.BLACK;

		var title:FlxText = new FlxText(0, 200, FlxG.width, "FORGE ENGINE");
		title.setFormat(null, 48, FlxColor.WHITE, "center");
		add(title);

		var subtitle:FlxText = new FlxText(0, 280, FlxG.width, "presioná ENTER para jugar (placeholder)");
		subtitle.setFormat(null, 16, FlxColor.GRAY, "center");
		add(subtitle);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		if (FlxG.keys.justPressed.ENTER)
		{
			FlxG.switchState(new PlayState());
		}
	}
}
