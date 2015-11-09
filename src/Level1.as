package
{
	import flash.display.MovieClip;
	
	import citrus.core.starling.StarlingState;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMaker2D;

	public class Level1 extends StarlingState
	{
		
		private var level:MovieClip;
		public function Level1(lvl:MovieClip)
		{
			
			super();
			level = lvl;
			var objectsUsed:Array = [Actor];
			
		}
		
		override public function initialize():void
		{
			super.initialize();
			
			var b2d:Box2D = new Box2D("box2d");
			b2d.visible = true;
			add(b2d);
			
			ObjectMaker2D.FromMovieClip(level);
		}
	}
}