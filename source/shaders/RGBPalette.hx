package shaders;

import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.system.FlxAssets.FlxShader;
import flixel.util.FlxColor;

/**
 * RGB palette shader — port directo del de Psych Engine.
 *
 * Idea: en vez de tener 4 sprites distintos (purple/blue/green/red) en el
 * atlas, tenés UN sprite en escala de grises y el shader lo remapea a los
 * colores de cada dirección. Así podés cambiar el color a runtime (para
 * notas custom, quantized colors, poison notes, etc.) sin re-cargar frames.
 *
 * Cada canal RGB de la textura se multiplica por el color asignado y se
 * suman: color final = tex.r*R + tex.g*G + tex.b*B. `mult` interpola
 * entre el color original y el remapeado (0 = original, 1 = full palette).
 */
class RGBPalette
{
	public var shader(default, null):RGBPaletteShader = new RGBPaletteShader();
	public var r(default, set):FlxColor;
	public var g(default, set):FlxColor;
	public var b(default, set):FlxColor;
	public var mult(default, set):Float;

	public function copyValues(tempShader:RGBPalette)
	{
		if (tempShader != null)
		{
			for (i in 0...3)
			{
				shader.r.value[i] = tempShader.shader.r.value[i];
				shader.g.value[i] = tempShader.shader.g.value[i];
				shader.b.value[i] = tempShader.shader.b.value[i];
			}
			shader.mult.value[0] = tempShader.shader.mult.value[0];
		}
		else shader.mult.value[0] = 0.0;
	}

	private function set_r(color:FlxColor)
	{
		r = color;
		shader.r.value = [color.redFloat, color.greenFloat, color.blueFloat];
		return color;
	}

	private function set_g(color:FlxColor)
	{
		g = color;
		shader.g.value = [color.redFloat, color.greenFloat, color.blueFloat];
		return color;
	}

	private function set_b(color:FlxColor)
	{
		b = color;
		shader.b.value = [color.redFloat, color.greenFloat, color.blueFloat];
		return color;
	}

	private function set_mult(value:Float)
	{
		mult = FlxMath.bound(value, 0, 1);
		shader.mult.value = [mult];
		return mult;
	}

	public function new()
	{
		r = 0xFFFF0000;
		g = 0xFF00FF00;
		b = 0xFF0000FF;
		mult = 1.0;
	}
}

/**
 * Handler que ata un RGBPalette a un sprite y permite modificarlo por
 * instancia sin pisar la palette compartida (COW: al primer cambio se
 * clona la original para este sprite). Igual que en Psych.
 */
class RGBShaderReference
{
	public var r(default, set):FlxColor;
	public var g(default, set):FlxColor;
	public var b(default, set):FlxColor;
	public var mult(default, set):Float;
	public var enabled(default, set):Bool = true;

	public var parent:RGBPalette;
	private var _owner:FlxSprite;
	private var _original:RGBPalette;

	public function new(owner:FlxSprite, ref:RGBPalette)
	{
		parent = ref;
		_owner = owner;
		_original = ref;
		owner.shader = ref.shader;

		@:bypassAccessor
		{
			r = parent.r;
			g = parent.g;
			b = parent.b;
			mult = parent.mult;
		}
	}

	private function set_r(value:FlxColor)
	{
		if (allowNew && value != _original.r) cloneOriginal();
		return (r = parent.r = value);
	}

	private function set_g(value:FlxColor)
	{
		if (allowNew && value != _original.g) cloneOriginal();
		return (g = parent.g = value);
	}

	private function set_b(value:FlxColor)
	{
		if (allowNew && value != _original.b) cloneOriginal();
		return (b = parent.b = value);
	}

	private function set_mult(value:Float)
	{
		if (allowNew && value != _original.mult) cloneOriginal();
		return (mult = parent.mult = value);
	}

	private function set_enabled(value:Bool)
	{
		_owner.shader = value ? parent.shader : null;
		return (enabled = value);
	}

	public var allowNew = true;

	private function cloneOriginal()
	{
		if (allowNew)
		{
			allowNew = false;
			if (_original != parent) return;

			parent = new RGBPalette();
			parent.r = _original.r;
			parent.g = _original.g;
			parent.b = _original.b;
			parent.mult = _original.mult;
			_owner.shader = parent.shader;
		}
	}
}

class RGBPaletteShader extends FlxShader
{
	@:glFragmentHeader('
		#pragma header

		uniform vec3 r;
		uniform vec3 g;
		uniform vec3 b;
		uniform float mult;

		vec4 flixel_texture2DCustom(sampler2D bitmap, vec2 coord) {
			vec4 color = flixel_texture2D(bitmap, coord);
			if (!hasTransform || color.a == 0.0 || mult == 0.0) {
				return color;
			}

			vec4 newColor = color;
			newColor.rgb = min(color.r * r + color.g * g + color.b * b, vec3(1.0));
			newColor.a = color.a;

			color = mix(color, newColor, mult);

			if (color.a > 0.0) {
				return vec4(color.rgb, color.a);
			}
			return vec4(0.0, 0.0, 0.0, 0.0);
		}')
	@:glFragmentSource('
		#pragma header

		void main() {
			gl_FragColor = flixel_texture2DCustom(bitmap, openfl_TextureCoordv);
		}')
	public function new()
	{
		super();
	}
}

/**
 * Paletas por defecto para las 4 direcciones (mismo mapeo que Psych: purple/blue/green/red).
 * Podés sobrescribirlas antes de crear notas para cambiar el skin global.
 */
class RGBDefaults
{
	public static var arrayRGB:Array<Array<FlxColor>> = [
		[0xFFC24B99, 0xFFFFFFFF, 0xFF3C1F56], // left  - purple
		[0xFF00FFFF, 0xFFFFFFFF, 0xFF1542B7], // down  - blue
		[0xFF12FA05, 0xFFFFFFFF, 0xFF0A4447], // up    - green
		[0xFFF9393F, 0xFFFFFFFF, 0xFF651038]  // right - red
	];

	public static function getPalette(noteData:Int):RGBPalette
	{
		var pal = new RGBPalette();
		var colors = arrayRGB[noteData % 4];
		pal.r = colors[0];
		pal.g = colors[1];
		pal.b = colors[2];
		return pal;
	}
}
