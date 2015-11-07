package
{
	import flash.display.Bitmap;
	import flash.media.Sound;
	import flash.utils.Dictionary;
	
	import starling.textures.Texture;
	import starling.textures.TextureAtlas;

	public class Assets
	{
		[Embed(source="../media/graphics/spritegenerator.png")]
		public static const SpriteGeneratorImage:Class;
		
		[Embed(source="../media/graphics/spritegenerator.xml", mimeType="application/octet-stream")]
		public static const SpriteGeneratorXML:Class;
		
		[Embed(source="../media/graphics/hero_still.png")]
		public static const DummySprite:Class;
		
		[Embed(source="../media/graphics/hero_strong.png")]
		public static const DashStrong:Class;
		
		[Embed(source="../media/graphics/hero_quick.png")]
		public static const DashWeak:Class;
		
		[Embed(source="../media/graphics/hero_still_ghost.png")]
		public static const hero_still_ghost:Class;
		
		[Embed(source="../media/graphics/hero_strong_ghost.png")]
		public static const hero_strong_ghost:Class;
		
		[Embed(source="../media/graphics/hero_quick_ghost.png")]
		public static const hero_quick_ghost:Class;
		
		[Embed(source="../media/graphics/particle.png")]
		public static const ParticleSprite:Class;
		
		
		[Embed(source="../media/graphics/monster.png")]
		public static const MonsterSprite:Class;

		private static var gameTextures:Dictionary = new Dictionary();
		private static var gameTextureAtlas:TextureAtlas;
		private static var gameSounds:Dictionary = new Dictionary();
		
		public static function getTexture(name:String):Texture{
			if(gameTextures[name] == undefined){
				var bitmap:Bitmap = new Assets[name]();
				gameTextures[name] = Texture.fromBitmap(bitmap);
			}
			return gameTextures[name];
		}
		
		public static function getAtlas():TextureAtlas{
			if(gameTextureAtlas == null){
				var texture:Texture = getTexture("SpriteGeneratorImage");
				var xml:XML = XML(new SpriteGeneratorXML());
				gameTextureAtlas = new TextureAtlas(texture,xml);
			}
			return gameTextureAtlas;
		}
	}
	
}