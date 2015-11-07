package
{
	import flash.geom.Point;
	import flash.utils.getDefinitionByName;
	import flash.utils.getQualifiedClassName;
	
	import Box2D.Collision.b2Manifold;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2ContactImpulse;
	import Box2D.Dynamics.b2ContactListener;
	import Box2D.Dynamics.b2Fixture;
	import Box2D.Dynamics.Contacts.b2Contact;
	
	import citrus.objects.Box2DPhysicsObject;
	

	public class GameContactListener extends b2ContactListener
	{
		public function GameContactListener()
		{
			super();
		}
		
		override public function BeginContact(contact:b2Contact):void{
			//trace(" something happens");
			if(!contact)
				return;
			
			var bodyA:b2Body = contact.GetFixtureA().GetBody();
			var bodyB:b2Body = contact.GetFixtureB().GetBody();
			
			var fixtureA:b2Fixture = contact.GetFixtureA();
			var fixtureB:b2Fixture = contact.GetFixtureB();
			
			var dataA:Actor = bodyA.GetUserData() as Actor;
			var dataB:Actor = bodyB.GetUserData() as Actor;
			
			dataA.active = fixtureA;
			dataB.active = fixtureB;
			
			if(!dataA || !dataB)
				return;
			
			
			Actor.mixActors(dataA as Actor,dataB as Actor);
		}
		override public function EndContact(contact:b2Contact):void{}
		override public function PostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{
			//trace("postsolve");
		}
		override public function PreSolve(contact:b2Contact, oldManifold:b2Manifold):void{
		
			//trace("presolve");
			
//			var player:Player;
//			var playerbox:b2Fixture;
//			var enemy:Enemy;
//			var bullet:Bullet;
//			var enemybox:b2Fixture;
//			var damage:Number=0;
			//			trace("oh boy I feel something happening");
			
			//make sure that shiznit existzzz
			
			//trace(dataA.name + " is getting frisky with " + dataB.name);
			
			
			
//			if(dataA is Player){
//				player = dataA as Player;
//				playerbox = fixtureA;
//			}else if(dataB is Player){
//				player = dataB as Player;
//				playerbox = fixtureB;
//			}
//			
//			if(dataA is Bullet && dataB is Player){
//				player = dataB as Player;
//				player.zen-=15;
//				player.damage();
//				bullet = dataA as Bullet;
//				bullet.kill = true;
//			}else if(dataB is Player && dataA is Bullet){
//				player = dataA as Player;
//				player.zen-=15;
//				player.damage();
//				bullet = dataB as Bullet;
//				bullet.kill = true;
//			}
//			
//			//get enemy
//			if(dataA is Enemy){
//				enemy = dataA as Enemy;
//				enemybox = fixtureA;
//			}else if(dataB is Enemy){
//				enemy = dataB as Enemy;
//				enemybox = fixtureB;
//			}
//			
//			if(player && enemy){
//				trace(player.state + " and " + playerbox.GetUserData().name);
//				if(playerbox.GetUserData() != player.PRIMARY){
//					contact.SetEnabled(false);
//				}
//				if(player.state == playerbox.GetUserData()){
//					
//					enemy.health = 0;
//				}
//			}
			
		
			//			enemy.health = -1;
			//			player.zen	 -= (playerbox.GetUserData() as Point).x*(enemybox.GetUserData() as Point).y;
			//			enemy.health -= (enemybox.GetUserData() as Point).x*(playerbox.GetUserData() as Point).y;
			
		
		}
	}
}