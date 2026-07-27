package objects;

import flixel.FlxSprite;
import flixel.util.FlxColor;

/**
 * The receptor sitting at the top of a strumline — the target notes
 * scroll toward. Lights up on a hit or on keypress. Placeholder art
 * for now; swap makeGraphic for real arrow sprites/animations later.
 */
class StrumNote extends FlxSprite
{
	public var noteDir:Int;
	public var playerStrum:Bool;

	public function new(x:Float, y:Float, noteDir:Int, playerStrum:Bool)
	{
		super(x, y);

		this.noteDir = noteDir;
		this.playerStrum = playerStrum;

		makeGraphic(40, 40, FlxColor.WHITE);
		alpha = 0.6;
	}

	public function playConfirm():Void
	{
		alpha = 1;
	}

	public function playStatic():Void
	{
		alpha = 0.6;
	}
}
