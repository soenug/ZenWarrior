package
{
	import flash.utils.Dictionary;
	import starling.textures.Texture;
	import flash.display.Bitmap;

	public class Assets
	{
		[Embed(source="../media/graphics/dummy.png")]
		public static const DummySprite:Class;
	
		private static var gameTextures:Dictionary = new Dictionary()
		
		public static function getTexture(name:String):Texture{
			if(gameTextures[name] == undefined){
				var bitmap:Bitmap = new Assets[name]();
				gameTextures[name] = Texture.fromBitmap(bitmap);
			}
			return gameTextures[name];
		}
	}
	
}