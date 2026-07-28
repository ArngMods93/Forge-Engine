package objects;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;

class StrumNote extends FlxSprite
{
	public var noteData:Int = 0;
	private var colArray:Array<String> = ['left', 'down', 'up', 'right'];

	public function new(x:Float, y:Float, noteData:Int)
	{
		super(x, y);
		this.noteData = noteData;

		var path:String = 'assets/images/noteSkins/NOTE_assets';
		
		try {
			frames = FlxAtlasFrames.fromSparrow(path + '.png', path + '.xml');
		} catch(e:Dynamic) {
			trace("ERROR: No se pudo cargar el atlas de los strums en " + path);
		}

		var col:String = colArray[noteData % 4];

		// Prefijos basados en tu XML
		animation.addByPrefix('static', 'arrow' + col.toUpperCase());
		animation.addByPrefix('pressed', col + ' press', 24, false);
		animation.addByPrefix('confirm', col + ' confirm', 24, false);

		antialiasing = true;
		scale.set(0.7, 0.7);
		updateHitbox();
		
		playStatic();
	}

	public function playStatic():Void
	{
		animation.play('static');
		centerOffsets();
		centerOrigin();
	}

	public function playPressed():Void
	{
		animation.play('pressed');
		centerOffsets();
		centerOrigin();
	}

	public function playConfirm():Void
	{
		animation.play('confirm');
		centerOffsets();
		centerOrigin();
	}
}