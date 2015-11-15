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
	
	import citrus.core.CitrusObject;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.physics.box2d.Box2DContactListener;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	

	public class GameContactListener extends Box2DContactListener
	{
		public function GameContactListener()
		{
			super();
		}
		
		override public function BeginContact(contact:b2Contact):void{
			
			super.BeginContact(contact);
			
			//trace(" something happens");
			if(!contact)
				return;
			
			var bodyA:b2Body = contact.GetFixtureA().GetBody();
			var bodyB:b2Body = contact.GetFixtureB().GetBody();
			
			var fixtureA:b2Fixture = contact.GetFixtureA();
			var fixtureB:b2Fixture = contact.GetFixtureB();
			
			var dataA:CitrusObject = bodyA.GetUserData();
			var dataB:CitrusObject = bodyB.GetUserData();
			
			if(!dataA || !dataB)
				return;

//			trace(dataA + " + " + dataA + " sitting in a tree" );
			
			if(dataA is Actor && dataB is Actor){
				(dataA as Actor).active = fixtureA;
				(dataB as Actor).active = fixtureB;
				Actor.mixActors(dataA as Actor,dataB as Actor);
			}
			
//			if(dataA is Player && dataB is Skullbaby){
//				trace("fag");
//				var skullbaby:Skullbaby = (dataB as Skullbaby);
//				skullbaby.setState(Skullbaby.ATTACK);
//			}else if(dataB is Player && dataA is Skullbaby){
//				trace("fag");
//				var skullbaby:Skullbaby = (dataA as Skullbaby);
//				skullbaby.setState(Skullbaby.ATTACK);
//			}
			
			
			
		}
		override public function EndContact(contact:b2Contact):void{
			
			super.EndContact(contact);
			
		}
		override public function PostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{
//			super.PostSolve(contact,b2ContactImpulse);
		}
		override public function PreSolve(contact:b2Contact, oldManifold:b2Manifold):void{
			super.PreSolve(contact,oldManifold);
			
//			//trace("presolve");
//			var bodyA:b2Body = contact.GetFixtureA().GetBody();
//			var bodyB:b2Body = contact.GetFixtureB().GetBody();
//			
//			var fixtureA:b2Fixture = contact.GetFixtureA();
//			var fixtureB:b2Fixture = contact.GetFixtureB();
//			
//			var dataA:Actor = bodyA.GetUserData() as Actor;
//			var dataB:Actor = bodyB.GetUserData() as Actor;
//			
//			var player:Player;
//			var playerbox:b2Fixture;
//			var enemy:ZenEnemy;
//			var enemybox:b2Fixture;
//
//			//get player
//			if(dataA is Player){
//				player = dataA as Player;
//				playerbox = fixtureA;
//			}else if(dataB is Player){
//				player = dataB as Player;
//				playerbox = fixtureB;
//			}

			//get enemy
//			if(dataA is ZenEnemy){
//				enemy = dataA as ZenEnemy;
//				enemybox = fixtureA;
//			}else if(dataB is ZenEnemy){
//				enemy = dataB as ZenEnemy;
//				enemybox = fixtureB;
//			}
//			
//			//disable contact for a moment
//			if(player && enemy){
//				if(playerbox.GetUserData() != player.PRIMARY){
//					contact.SetEnabled(false);
//				}
//			}
			
		}
	}
}