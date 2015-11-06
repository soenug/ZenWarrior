package
{
	import flash.utils.Dictionary;
	import starling.textures.Texture;
	import flash.display.Bitmap;
	import flash.media.Sound;

	public class Assets
	{
		[Embed(source="../media/graphics/dummy.png")]
		public static const DummySprite:Class;
		
		[Embed(source="../media/graphics/particle.png")]
		public static const ParticleSprite:Class;
		
		[Embed(source="../media/graphics/dash_strong.png")]
		public static const DashStrong:Class;
		
		[Embed(source="../media/graphics/dash_weak.png")]
		public static const DashWeak:Class;
		
		[Embed(source="../media/graphics/monster.png")]
		public static const MonsterSprite:Class;

		private static var gameTextures:Dictionary = new Dictionary();
		private static var gameSounds:Dictionary = new Dictionary();
		
		public static function getTexture(name:String):Texture{
			if(gameTextures[name] == undefined){
				var bitmap:Bitmap = new Assets[name]();
				gameTextures[name] = Texture.fromBitmap(bitmap);
			}
			return gameTextures[name];
		}
	}
	
}