package
{
	import flash.display.BitmapData;
	import flash.geom.ColorTransform;
	
	import citrus.objects.CitrusSprite;
	
	import starling.display.Image;
	import starling.display.Shape;
	import starling.display.materials.StandardMaterial;
	import starling.textures.Texture;
	
	public class Particle extends CitrusSprite
	{
		private static var angle:Number = 0;
		
		public function Particle(name:String, params:Object=null)
		{
	
			super(name, params);
			
			var circle:Shape = new Shape();
			var material:StandardMaterial = Assets.STANDARD_MATERIAL;
			var radius:int = Math.random()*180+20;
			var offset:Number = .7;
			
			//set the material
			material.alpha = (Math.random()*.3+.1)/2;
			material.color = 0xFF00FF;
			
			//create outer shape
			circle.graphics.beginMaterialFill(material);
			circle.graphics.drawRoundRect(0,0,radius,radius,radius*.25);
			
			//create innershape
			circle.graphics.drawRoundRect(
				radius*(1-offset)/2,
				radius*(1-offset)/2,
				radius*offset,radius*offset,
				radius*.25*offset);
		
			//set the values
			_view = circle;
			_registration = "center";
			_parallaxX = 250/radius;
			_parallaxY = 250/radius;
			_group = 51;
			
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
		}
	}
}