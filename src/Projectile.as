package
{
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.geom.Point;
	
	import citrus.objects.CitrusSprite;
	
	import starling.display.Image;
	import starling.textures.Texture;

	public class Projectile 
	{
		private var _speed:Number;
		private var _angle:Number;
		private var _citrusSprite:CitrusSprite;
		
		public function Projectile(speed:Number,angle:Number,citrusSprite:CitrusSprite){
			_speed=speed;
			_angle=angle;
			_citrusSprite=citrusSprite;
		}

		public function get citrusSprite():CitrusSprite
		{
			return _citrusSprite;
		}

		public function set citrusSprite(value:CitrusSprite):void
		{
			_citrusSprite = value;
		}

		public function get speed():Number
		{
			return _speed;
		}

		public function set speed(value:Number):void
		{
			_speed = value;
		}

		public function get angle():Number
		{
			return _angle;
		}

		public function set angle(value:Number):void
		{
			_angle = value;
		}

	}
}