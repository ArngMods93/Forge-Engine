package objects;

import flixel.FlxSprite;
import flixel.graphics.frames.FlxAtlasFrames;
import shaders.RGBPalette;

class Note extends FlxSprite
{
	public var strumTime:Float = 0;
	public var noteData:Int = 0;
	public var mustPress:Bool = false;
	public var isSustainNote:Bool = false;

	public var wasHit:Bool = false;
	public var tooLate:Bool = false;
	public var canBeHit:Bool = false;

	// Referencia al shader RGB — permite recolorear la nota por instancia
	// (ej: notas custom, quantized, poison) sin tocar la palette global.
	public var rgbShader:RGBShaderReference;

	// Prefijos "neutros" del atlas — todas las notas usan el mismo sprite base
	// y el color final lo mete RGBPalette. Si tu atlas todavía tiene los
	// prefijos viejos por color (purple0000, blue0000...), dejamos fallback.
	private static var directionPrefix:Array<String> = ['left', 'down', 'up', 'right'];
	private static var legacyColorPrefix:Array<String> = ['purple', 'blue', 'green', 'red'];

	public function new(strumTime:Float, noteData:Int, mustPress:Bool, isSustainNote:Bool = false)
	{
		super();

		this.strumTime = strumTime;
		this.noteData = noteData;
		this.mustPress = mustPress;
		this.isSustainNote = isSustainNote;

		var path:String = 'assets/images/noteSkins/NOTE_assets';

		try
		{
			frames = FlxAtlasFrames.fromSparrow(path + '.png', path + '.xml');
		}
		catch (e:Dynamic)
		{
			trace("ERROR: No se pudo cargar el atlas de las notas en " + path);
		}

		loadAnimations();

		antialiasing = true;
		scale.set(0.7, 0.7);
		updateHitbox();

		// Aplicamos el shader RGB con la paleta por defecto de esta dirección.
		// Si más adelante querés notas de otro color, cambiás rgbShader.r/g/b.
		rgbShader = new RGBShaderReference(this, RGBDefaults.getPalette(noteData));
	}

	function loadAnimations():Void
	{
		var color:String = legacyColorPrefix[noteData % 4];

		if (isSustainNote)
		{
			animation.addByPrefix('hold', color + ' hold piece');
			animation.addByPrefix('end', color + ' hold end');
			animation.play('hold');
		}
		else
		{
			animation.addByPrefix('scroll', color + '0');
			animation.play('scroll');
		}
	}

	override function update(elapsed:Float)
	{
		super.update(elapsed);
	}
}
