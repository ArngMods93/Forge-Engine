package objects;

import flixel.FlxSprite;
import flixel.util.FlxColor;

/**
 * A single note. Doesn't do much on its own — PlayState handles spawning,
 * scrolling and hit detection. This just carries the note's data around
 * and draws a placeholder graphic until we've got real sprites.
 */
class Note extends FlxSprite
{
	public var strumTime:Float;
	public var noteDir:Int; // 0 = left, 1 = down, 2 = up, 3 = right
	public var sustainLength:Float;
	public var isSustainNote:Bool = false;
	public var noteType:String = "";
	public var mustPress:Bool; // true = this one's the player's to hit
	public var wasHit:Bool = false;
	public var tooLate:Bool = false;
	public var canBeHit:Bool = false;

	static var dirColors:Array<FlxColor> = [0xFFC24B99, 0xFF00FFFF, 0xFF12FA05, 0xFFF9393F];

	public function new(strumTime:Float, noteDir:Int, sustainLength:Float, mustPress:Bool, isSustainNote:Bool = false)
	{
		super();

		this.strumTime = strumTime;
		this.noteDir = noteDir;
		this.sustainLength = sustainLength;
		this.mustPress = mustPress;
		this.isSustainNote = isSustainNote;

		// Placeholder art: a colored block until real arrow sprites/animations
		// are wired up. Sustain segments are drawn thinner so they read as a tail.
		if (isSustainNote)
		{
			makeGraphic(12, 30, dirColors[noteDir % 4]);
		}
		else
		{
			makeGraphic(40, 40, dirColors[noteDir % 4]);
		}

		antialiasing = true;
	}
}
