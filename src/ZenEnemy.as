package 
{
	import citrus.objects.Box2DPhysicsObject;
	
	public class ZenEnemy extends Actor
	{
		
		public function ZenEnemy(name:String, params:Object=null)
		{
			super(name, params);
			
			_allianceCategory = BDVars.ENEMY_MASK;
			_allianceMask = BDVars.ENEMY_MASK;
			
		}
		
		override protected function createFixture():void{
			
			_fixtureDef.filter.categoryBits = BDVars.ENEMY_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK | BDVars.PLAYER_MASK | BDVars.WALL_MASK | BDVars.SWORD_MASK;

		}
	}
}