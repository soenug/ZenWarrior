package
{
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.geom.ColorTransform;
	import citrus.objects.CitrusSprite;
	import starling.display.Image;
	import starling.textures.Texture;
	
	public class Particle extends CitrusSprite
	{
		private static var angle:Number = 0;
		
		public function Particle(name:String, params:Object=null)
		{
		
//			params.group = 51;
			super(name, params);
			
			var circle:Shape = new Shape();
			var colorTransform:ColorTransform = new ColorTransform(1,1,1,(Math.random()*.3+.1)/2,255,0,255,0);
			var radius:int = Math.random()*180+20;
			var offset:Number = .7;
			var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
			
			//create outer shape
			circle.graphics.beginFill(0x000000);
			circle.graphics.drawRoundRect(radius/2,radius/2,radius,radius,radius*.25,radius*.25);
			
			//create innershape
			circle.graphics.beginFill(0x000000);
			circle.graphics.drawRoundRect(
				radius/2+radius*(1-offset)/2,
				radius/2+radius*(1-offset)/2,
				radius*offset,radius*offset,
				radius*.25*offset,radius*.25*offset);
			
			//draw the bmp
			bmpData.draw(circle,null,colorTransform);
			
			var texture:Texture = Texture.fromBitmapData(bmpData);
			var image:Image = new Image(texture);
			
			//set the values
			_view = image;
			_registration = "center";
			_parallaxX = 250/radius;
			_parallaxY = 250/radius;
			_group = 51;
//			_parallaxX = radius/200;
//			_parallaxY = radius/200;
			
		}
		
		override public function update(timeDelta:Number):void{
			super.update(timeDelta);
			rotation = angle;
		}
		
		public function reset():void{
			
		}
		
		public static function updateAngle():void{
			angle+=.25;
			angle%=180;
//			trace(angle);
		}
	}
}