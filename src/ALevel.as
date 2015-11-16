package
{
	import flash.utils.getQualifiedClassName;
	
	import citrus.core.starling.StarlingState;
	import citrus.objects.rube.IRubeObject;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMakerStarling2;
	
	import org.osflash.signals.Signal;
	
	public class ALevel extends StarlingGameState {
		
		public var lvlEnded:Signal;
		public var restartLevel:Signal;
		protected var _level:Class;
		private var objectsUsed:Vector.<Class>;
		public var vRubeObjects:Vector.<IRubeObject>;
		private var _nameLevel:String;
		
		public function ALevel(level:Class = null) {
			super();

			_nameLevel = getQualifiedClassName(level);
			_level = level;
			
			lvlEnded = new Signal();
			restartLevel = new Signal();
			
			//this should not be used, our levels are not stored this way
			// Useful for not forgetting to import object from the Level Editor
			objectsUsed = new Vector.<Class>;
			objectsUsed.push(LargePlatform, Skullbaby, Player, Bullet, Wall);
		}
		
		
		override public function initialize():void {
			
			super.initialize();
			
			trace(_level);
			var JSONData:String = Assets.getJSON(_level);
			objectsUsed.push( Ground );
			
			trace("JSON",this,JSONData.length);
			
			vRubeObjects = ObjectMakerStarling2.FromRUBE( 
				JSONData,
				objectsUsed);	
			
		}

		public function get nameLevel():String
		{
			return _nameLevel;
		}

		public function set nameLevel(value:String):void
		{
			_nameLevel = value;
		}

	}
}
