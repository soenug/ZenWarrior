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
			//_view = new Image(Assets.getTexture("DummySprite"));
			_width = 1;
			_height = 1;
			//_ce.stage.addEventListener(Event.ENTER_FRAME,resetAttack);
			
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
			//_bodyDef.fixedRotation = true;
			//_bodyDef.angularDamping =.1;
			
			//_hand_bDef = new b2BodyDef();
			//_hand_bDef.type = b2Body.b2_dynamicBody;
			//_hand_bDef.position = new b2Vec2(_x, _y);
			//_hand_bDef.angle = _rotation;
			
		}
		
		override protected function createBody():void{
			
			super.createBody();

			//_hand_body = _box2D.world.CreateBody(_hand_bDef) as b2Body;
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
			sword_shape.SetAsVector(vertices,7);//SetAsOrientedBox(1.6,.25,new b2Vec2(-1,-1));
			_shape = sword_shape;
			
//			var hand_shape:b2PolygonShape = new b2PolygonShape();
//			hand_shape.SetAsOrientedBox(.25,.25,new b2Vec2(.5,-1));
			//_hand_shape = hand_shape;
			
		}
		
		override protected function defineFixture():void{
			
			super.defineFixture();
			_fixtureDef.friction = 0;
			_fixtureDef.restitution = 0;
			
			_fixtureDef = new b2FixtureDef();
			_fixtureDef.shape = _shape;
			_fixtureDef.density = 1;
			_fixtureDef.friction = 0.6;
			_fixtureDef.isSensor = true;
			
			//_hand_fDef = new b2FixtureDef();
			//_hand_fDef.shape = _hand_shape;
			//_hand_fDef.density = 1;
			//_hand_fDef.friction = 0.6;
			
			//_fixtureDef.filter.categoryBits = PhysicsCollisionCategories.Get("GoodGuys");
			//_fixtureDef.filter.maskBits = PhysicsCollisionCategories.GetAll();
			
		}
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			_fixture = _body.CreateFixture(_fixtureDef);
//			_hand_fixture = _hand_body.CreateFixture(_hand_fDef);
			
		}
		
		override protected function defineJoint():void{
			
			_swordToHand_jointDef = new b2WeldJointDef();
			_swordToHand_jointDef.bodyA = _player.body;;
			_swordToHand_jointDef.bodyB = _body;
//			_swordToHand_jointDef.lowerAngle = 0 * Math.PI; // 0 degrees 
//			_swordToHand_jointDef.upperAngle =  1 * Math.PI; // 180 degrees 
//			_swordToHand_jointDef.enableMotor = true;
//			_swordToHand_jointDef.referenceAngle = 0;
//			_swordToHand_jointDef.enableLimit = true;
//			_swordToHand_jointDef.maxMotorTorque = 6;
//			_swordToHand_jointDef.motorSpeed = 0;
//			_swordToHand_jointDef.localAnchorA.Set(0,0);
//			_swordToHand_jointDef.localAnchorB.Set(0,0);
						
		}
		
		
		override protected function createJoint():void{
			
			super.createJoint();
			
//			_handToPlayer_joint = _box2D.world.CreateJoint(_handToPlayer_jointDef) as b2WeldJoint;
//			_handToPlayer_joint.SetUserData(this);
			
			_swordToHand_joint = _box2D.world.CreateJoint(_swordToHand_jointDef) as b2WeldJoint;
//			_swordToHand_joint.SetUserData(this);
			
			
			
		}
		
		override public function handleBeginContact(contact:b2Contact):void{}
		override public function handleEndContact(contact:b2Contact):void{}
		override public function handlePostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{}
		override public function handlePreSolve(contact:b2Contact, oldManifold:b2Manifold):void{}
		
		public function beginAttack(type:String):void
		{
			
			trace("enter" );
			_body.SetAngle(0);
			_body.SetAngularVelocity(.5);
//			switch(attack){
//				case "dash":
//					_body.ApplyTorque(.2);
//					trace("dash!");
//					break;
//			}
			
		}
		
		
		
		protected function resetAttack(event:Event):void
		{
//			if(_swordToHand_joint.GetJointAngle() >= _swordToHand_joint.GetUpperLimit()){
//				trace("too big");
//				_swordToHand_joint.SetMotorSpeed(.01);
//			}else if(_swordToHand_joint.GetJointAngle() <= _swordToHand_joint.GetLowerLimit()){
//				_swordToHand_joint.SetMotorSpeed(-.01);
//				trace("too small");
//			}
		}
		
		public function endAttack(type:String):Object
		{
			trace("end");
			_body.SetAngle(0);
			_body.SetAngularVelocity(0);
			return null;
		}
	}
	
	
}