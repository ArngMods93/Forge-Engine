package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.effects.FlxFlicker;
import objects.AtlasSprite;

/**
 * Forge's main menu.
 * Uses the supplied Sparrow atlases and supports both mouse and keyboard.
 */
class MainMenuState extends FlxState
{
	static inline var MENU_PATH:String = "assets/images/menu/";
	static inline var SOUND_PATH:String = "assets/sounds/";

	var entries:Array<MenuEntry>;
	var selected:Int = 0;
	var selectedSomething:Bool = false;
	var mouseIdleTime:Float = 0;

	override public function create():Void
	{
		super.create();

		var background = new FlxSprite().loadGraphic(MENU_PATH + "menuBG.png");
		background.setGraphicSize(FlxG.width, FlxG.height);
		background.updateHitbox();
		add(background);

		entries = [
			new MenuEntry("storymode", 85, function() FlxG.switchState(new StoryMenuState())),
			new MenuEntry("freeplay", 215, function() FlxG.switchState(new FreeplayState())),
			new MenuEntry("credits", 345, null),
			new MenuEntry("optionsButton", FlxG.height - 285, null, 55)
		];
		for (entry in entries) add(entry.sprite);

		if (FlxG.sound.music == null || !FlxG.sound.music.playing)
			FlxG.sound.playMusic("assets/music/freakyMenu.ogg", 0.7, true);

		FlxG.mouse.visible = true;
		refreshSelection();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (selectedSomething) return;

		var mouseMoved = FlxG.mouse.deltaScreenX != 0 || FlxG.mouse.deltaScreenY != 0;
		if (mouseMoved)
		{
			mouseIdleTime = 0;
			FlxG.mouse.visible = true;
		}
		else
		{
			mouseIdleTime += elapsed;
			if (mouseIdleTime > 2) FlxG.mouse.visible = false;
		}

		var hoveredIndex = getHoveredIndex();
		if (hoveredIndex != -1)
		{
			mouseIdleTime = 0;
			FlxG.mouse.visible = true;
			select(hoveredIndex);
		}

		if (FlxG.keys.justPressed.UP) select((selected - 1 + entries.length) % entries.length);
		if (FlxG.keys.justPressed.DOWN) select((selected + 1) % entries.length);

		// Mouse only confirms a button it is actually over. Enter confirms selection.
		if (FlxG.keys.justPressed.ENTER || (FlxG.mouse.justPressed && hoveredIndex != -1))
			activate(entries[selected]);

		if (FlxG.keys.justPressed.ESCAPE)
		{
			FlxG.sound.play(SOUND_PATH + "cancelMenu.ogg");
			FlxG.switchState(new TitleState());
		}
	}

	function getHoveredIndex():Int
	{
		for (i in 0...entries.length)
			if (FlxG.mouse.overlaps(entries[i].sprite)) return i;
		return -1;
	}

	function select(index:Int):Void
	{
		if (selected == index) return;
		selected = index;
		FlxG.sound.play(SOUND_PATH + "scrollMenu.ogg");
		refreshSelection();
	}

	function refreshSelection():Void
	{
		for (i in 0...entries.length)
			entries[i].sprite.animation.play(i == selected ? "selected" : "idle");
	}

	function activate(entry:MenuEntry):Void
	{
		if (entry.action == null)
		{
			FlxG.sound.play(SOUND_PATH + "cancelMenu.ogg");
			return;
		}

		selectedSomething = true;
		FlxG.mouse.visible = false;
		FlxG.sound.play(SOUND_PATH + "confirmMenu.ogg");
		FlxFlicker.flicker(entry.sprite, 0.45, 0.06, false, false, function(_) entry.action());
	}
}

private class MenuEntry
{
	public var sprite:AtlasSprite;
	public var action:Void->Void;

	public function new(asset:String, y:Float, action:Void->Void, x:Float = -1)
	{
		this.action = action;
		var base = "assets/images/menu/mainMenu/" + asset;
		sprite = new AtlasSprite(0, y).loadSparrow(base);
		var prefix = asset == "optionsButton" ? "options" : asset;
		sprite.addLoop("idle", prefix + " idle");
		sprite.addLoop("selected", prefix + " selected");
		sprite.animation.play("idle");
		if (x < 0)
			sprite.screenCenter(X);
		else
			sprite.x = x;
	}
}
