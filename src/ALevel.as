package
{
	import citrus.core.State;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.objects.rube.IRubeObject;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMakerStarling2;
	
	import org.osflash.signals.Signal;
	
	import starling.display.MovieClip;
	
	public class ALevel extends State {
		
		public var lvlEnded:Signal;
		public var restartLevel:Signal;
		protected var _level:String;
		private var objectsUsed:Vector.<Class>;
		
		public function ALevel(level:String = null) {
			super();
			
			_level = level;
			
			lvlEnded = new Signal();
			restartLevel = new Signal();
			
			//this should not be used, our levels are not stored this way
			// Useful for not forgetting to import object from the Level Editor
			objectsUsed = new Vector.<Class>;
		}
		
		override public function initialize():void {
			super.initialize();
			
			var box2d:Box2D = new Box2D("Box2D");
			add(box2d);
			
			var JSONData:String = Assets.getJSON(_level);
			objectsUsed.push( Ground );
			
			var vRubeObjects:Vector.<IRubeObject> = ObjectMakerStarling2.FromRUBE( 
				JSONData,
				objectsUsed,
				_ce as StarlingCitrusEngine);
			
		}
	}
}
