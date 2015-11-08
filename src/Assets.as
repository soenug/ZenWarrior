package
{
	import flash.display.Bitmap;
	import flash.media.Sound;
	import flash.utils.Dictionary;
	
	import starling.textures.Texture;
	import starling.textures.TextureAtlas;


	public class Assets
	{
		[Embed(source="../media/graphics/sprites.png")]
		public static const spritesPNG:Class;
		
		[Embed(source="../media/graphics/sprites.xml", mimeType="application/octet-stream")]
		public static const spritesXML:Class;

		private static var gameTextures:Dictionary = new Dictionary();
		private static var gameTextureAtlas:TextureAtlas;
		private static var gameSounds:Dictionary = new Dictionary();
		
		//LIST OF ALL TEXTURE NAMES HERE
		public static const HERO_IDLE:String = "hero_idle";
		public static const HERO_WALK:String = "hero_walk";
		public static const HERO_RUN:String = "hero_run";
		public static const HERO_SPRINT:String = "hero_sprint";
		public static const HERO_PIVOT:String = "hero_pivot";
		public static const GHOST_DASH:String = "ghost_dash";
		public static const HERO_DASH:String = "hero_dash";
		public static const HERO_SLASH:String = "hero_slash";
		
		public static const ENEMY_SKULLBABY_IDLE:String = "enemy_skullbaby.png";
		public static const ENEMY_SKULLBABY_DIE:String = "enemy_skullbaby_die";
		public static const ENEMY_BULLET:String = "enemy_bullet.png";
		
		public static const HERO_ASSETS:Array.<String> = 
			[HERO_WALK,HERO_IDLE,HERO_RUN,HERO_SPRINT,
				HERO_PIVOT,GHOST_DASH,HERO_DASH,HERO_SLASH];
		
		public static var ENEMY_SKULLBABY_ASSETS:Array.<String> = 
			[ENEMY_SKULLBABY_IDLE,ENEMY_SKULLBABY_DIE];
		
		
		public static function getTexture(name:String):Texture{
			if(gameTextures[name] == undefined){
				var bitmap:Bitmap = new Assets[name]();
				gameTextures[name] = Texture.fromBitmap(bitmap);
			}
			return gameTextures[name];
		}
		
		public static function getAtlas():TextureAtlas{
			if(gameTextureAtlas == null){
				var texture:Texture = getTexture("spritesPNG");
				var xml:XML = XML(new spritesXML());
				gameTextureAtlas = new TextureAtlas(texture,xml);
			}
			return gameTextureAtlas;
		}
	}
	
}