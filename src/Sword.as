package
{
	import flash.events.Event;
	
	import Box2D.Collision.b2Manifold;
	import Box2D.Collision.Shapes.b2CircleShape;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Mat22;
	import Box2D.Common.Math.b2Transform;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2ContactImpulse;
	import Box2D.Dynamics.b2Fixture;
	import Box2D.Dynamics.b2FixtureDef;
	import Box2D.Dynamics.Contacts.b2Contact;
	import Box2D.Dynamics.Joints.b2JointDef;
	import Box2D.Dynamics.Joints.b2RevoluteJoint;
	import Box2D.Dynamics.Joints.b2RevoluteJointDef;
	import Box2D.Dynamics.Joints.b2WeldJoint;
	import Box2D.Dynamics.Joints.b2WeldJointDef;
	
	import citrus.core.CitrusEngine;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.physics.PhysicsCollisionCategories;
	import citrus.physics.box2d;
	import citrus.physics.box2d.Box2D;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	import citrus.view.ISpriteView;
	
	import enemies.Skullbaby;
	
	import starling.display.Image;
	
	public class Sword extends Box2DPhysicsObject
	{
		
		//value to offset underlying physics object size 
		//positive numbers increase forgiveness while
		//negative numbers decrease forgiveness
		private var collisionForgiveness:Number = .8;
	
		private var _swordToHand_jointDef:b2WeldJointDef;
		private var _swordToHand_joint:b2WeldJoint;
//		
		private var _player:Player;
		
		private var _hand_body:b2Body;
		private var _hand_bDef:b2BodyDef;
		private var _hand_fixture:b2Fixture;
		private var _hand_fDef:b2FixtureDef;
		private var _hand_shape:b2Shape;
		
		private var _handToPlayer_jointDef:b2WeldJointDef;
		private var _handToPlayer_joint:b2WeldJoint;
	
		
		public function Sword(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
			_player = params.player;
			
			super(name, params);
			_width = 1;
			_height = 1;
			
		}
		
		override public function addPhysics():void {
			
			if (!_box2D)
				throw new Error("Cannot create a Box2DPhysicsObject when a Box2D object has not been added to the state.");
			
			//Override these to customize your Box2D initialization. Things must be done in this order.
			defineBody();
			createBody();
			createShape();
			defineFixture();
			createFixture();
			defineJoint();
			createJoint();
		}
		
		override protected function defineBody():void{
			
			super.defineBody();
			
			_bodyDef = new b2BodyDef();
			_bodyDef.type = b2Body.b2_dynamicBody;
			_bodyDef.position = new b2Vec2(_x, _y);
			_bodyDef.angle = 0;
			_bodyDef.allowSleep = false;
			
		}
		
		override protected function createBody():void{
			
			super.createBody();
			
		}
		
		
		override protected function createShape():void{
			
			var radius:Number = 2.5;
			var vertices:Vector.<b2Vec2> = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0,0));
			for (var i:int = 0; i < 6; i++) {
				var angle:Number = i / 6.0 * .5* Math.PI - Math.PI/4;
				radius+=.3;
				vertices.push(new b2Vec2( radius * Math.cos(angle), 1.2*radius * Math.sin(angle) ));
			}
			var sword_shape:b2PolygonShape = new b2PolygonShape();
			sword_shape.SetAsVector(vertices,7);
			_shape = sword_shape;
			
		}
		
		override protected function defineFixture():void{
			
			super.defineFixture();
			_fixtureDef = new b2FixtureDef();
			_fixtureDef.shape = _shape;
			_fixtureDef.density = 1;
			_fixtureDef.friction = 0;
//			_fixtureDef.isSensor = true;
			
//			_fixtureDef.filter.categoryBits = PhysicsCollisionCategories.Get("Enemies");
//			_fixtureDef.filter.maskBits = PhysicsCollisionCategories.GetAll();
			
		}
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			_fixture = _body.CreateFixture(_fixtureDef);
			
		}
		
		override protected function defineJoint():void{
			
			_swordToHand_jointDef = new b2WeldJointDef();
			_swordToHand_jointDef.bodyA = _player.body;;
			_swordToHand_jointDef.bodyB = _body;						
		}
		
		
		override protected function createJoint():void{
			
			super.createJoint();
			
			_swordToHand_joint = _box2D.world.CreateJoint(_swordToHand_jointDef) as b2WeldJoint;
			_swordToHand_joint.SetUserData(this);
			
		}
		
		override public function handleBeginContact(contact:b2Contact):void{}
		override public function handleEndContact(contact:b2Contact):void{}
		override public function handlePostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{}
		override public function handlePreSolve(contact:b2Contact, oldManifold:b2Manifold):void{}
	
	}
	
	
}