package
{
	import starling.display.Sprite;
	import starling.text.TextField;
	import citrus.view.starlingview.StarlingCamera;
	import flash.geom.Point;
	
	public class Game extends Sprite
	{
		protected var camTarget:Point = new Point();
		protected var _camera:StarlingCamera;
		public function Game()
		{
			var textField:TextField = new TextField(400, 300, "Welcome to Starling!");
			addChild(textField);
			
			
		}
	}
}