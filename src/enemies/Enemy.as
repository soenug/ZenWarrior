package enemies
{
	import citrus.objects.Box2DPhysicsObject;
	
	public class Enemy extends Box2DPhysicsObject
	{
		private var _health:int;
		
		public function Enemy(name:String, params:Object=null)
		{
			super(name, params);
		}
		
		public function get health():int
		{
			return _health;
		}
		
		public function set health(value:int):void
		{
			_health = value;
		}
		
		override protected function createFixture():void{
			
			_fixtureDef.filter.categoryBits = BDVars.ENEMY_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK | BDVars.PLAYER_MASK | BDVars.WALL_MASK | BDVars.SWORD_MASK;
		}
	}
}