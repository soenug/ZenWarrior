package 
{
	import citrus.objects.Box2DPhysicsObject;
	
	public class ZenEnemy extends Actor
	{
		private var _ghost:Boolean = false;
		
		public function ZenEnemy(name:String, params:Object=null)
		{
			super(name, params);
			
			_ghost = params.ghost;
			_allianceCategory = BDVars.ENEMY_MASK;
			_allianceMask = BDVars.ENEMY_MASK;
			
		}
		
		override protected function createFixture():void{
			
			if(_ghost){
				_fixtureDef.filter.categoryBits = 1 << 10;
				_fixtureDef.filter.maskBits = 1 << 10| BDVars.PLAYER_MASK | BDVars.WALL_MASK | BDVars.SWORD_MASK;
			}else{
				_fixtureDef.filter.categoryBits = BDVars.ENEMY_MASK;
				_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK | BDVars.PLAYER_MASK | BDVars.WALL_MASK | BDVars.SWORD_MASK;
			}
			

		}
	}
}