package objects;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;

class Note extends FlxSprite
{
	public var strumTime:Float = 0;
	public var noteData:Int = 0;
	public var mustPress:Bool = false;
	public var isSustainNote:Bool = false;
	
	public var wasHit:Bool = false;
	public var tooLate:Bool = false;
	public var canBeHit:Bool = false;

	private var colorArray:Array<String> = ['purple', 'blue', 'green', 'red'];

	public function new(strumTime:Float, noteData:Int, mustPress:Bool, isSustainNote:Bool = false)
	{
		super();

		this.strumTime = strumTime;
		this.noteData = noteData;
		this.mustPress = mustPress;
		this.isSustainNote = isSustainNote;

		// Ruta corregida: quitamos el .png/.xml final para que FlxAtlasFrames lo maneje
		var path:String = 'assets/images/noteSkins/NOTE_assets';
		
		try {
			frames = FlxAtlasFrames.fromSparrow(path + '.png', path + '.xml');
		} catch(e:Dynamic) {
			trace("ERROR: No se pudo cargar el atlas de las notas en " + path);
		}

		var color:String = colorArray[noteData % 4];

		if (isSustainNote)
		{
			animation.addByPrefix('hold', color + ' hold piece');
			animation.addByPrefix('end', color + ' hold end');
			animation.play('hold');
		}
		else
		{
			// Basado en tu XML: purple0000, blue0000, etc.
			animation.addByPrefix('scroll', color + '0');
			animation.play('scroll');
		}

		antialiasing = true;
		scale.set(0.7, 0.7);
		updateHitbox();
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
	}
}