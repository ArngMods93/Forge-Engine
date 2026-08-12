package objects;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;

/** Shared Sparrow/XML atlas loader for menu sprites and future character art. */
class AtlasSprite extends FlxSprite
{
	public function new(x:Float = 0, y:Float = 0)
	{
		super(x, y);
	}

	public function loadSparrow(assetBase:String):AtlasSprite
	{
		frames = FlxAtlasFrames.fromSparrow(assetBase + ".png", assetBase + ".xml");
		return this;
	}

	public function addLoop(name:String, prefix:String, frameRate:Int = 24):Void
	{
		animation.addByPrefix(name, prefix, frameRate, true);
	}
}
