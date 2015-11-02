package
{
	import starling.display.Image;
	import starling.display.Sprite;
	import starling.events.Event;
	import citrus.core.CitrusObject;
	import citrus.objects.CitrusSprite;
	
	public class Particle extends CitrusSprite
	{
		private var _speedX:Number;
		private var _speedY:Number;
		private var _image:Image;
		private var _parallax:Number;
		public function Particle()
		{
			super("particle");
			_image = new Image(Assets.getTexture("ParticleSprite"));
			_image.x = _image.width*.5;
			_image.y = image.height*.5;
			_view = _image;
			_registration = "center";
			
		}
	

		public function get parallax():Number
		{
			return _parallax;
		}

		public function set parallax(value:Number):void
		{
			_parallax = value;
		}

		public function get speedY():Number
		{
			return _speedY;
		}

		public function set speedY(value:Number):void
		{
			_speedY = value;
		}

		public function get speedX():Number
		{
			return _speedX;
		}

		public function set speedX(value:Number):void
		{
			_speedX = value;
		}

		public function get image():Image
		{
			return _image;
		}

		public function set image(value:Image):void
		{
			_image = value;
		}

	}
}