package
{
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
	
	import citrus.core.CitrusEngine;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.physics.PhysicsCollisionCategories;
	import citrus.physics.box2d;
	import citrus.physics.box2d.Box2D;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	import citrus.view.ISpriteView;
	
	import starling.display.Image;

	public class Player extends Box2DPhysicsObject
	{
		
		//value to offset underlying physics object size 
		//positive numbers increase forgiveness while
		//negative numbers decrease forgiveness
		private var collisionForgiveness:Number = .8;
		
		private var _sword_body:b2Body;
		private var _sword_bDef:b2BodyDef;
		private var _sword_fixture:b2Fixture;
		private var _sword_fDef:b2FixtureDef;
		private var _sword_shape:b2Shape;
		private var _swordToHand_jointDef:b2RevoluteJointDef;
		private var _swordToHand_joint:b2RevoluteJoint;
		

		private var _hand_body:b2Body;
		private var _hand_bDef:b2BodyDef;
		private var _hand_fixture:b2Fixture;
		private var _hand_fDef:b2FixtureDef;
		private var _hand_shape:b2Shape;
		private var _handDef:b2RevoluteJointDef;
		private var _hand:b2RevoluteJoint;
		private var _handToBody_jointDef:b2RevoluteJointDef;
		private var _handToBody_joint:b2RevoluteJoint;
		private var _minSpeed:Number;
		private var _maxSpeed:Number;
		private var _currentSpeed:Number;
		private var _state:Number;
		private var _zenRegen:Number;
		private var _zen:Number;
		private var _zenModifier:Number;
		
		public var l:Number = 0;
		public const STILL:Number = l++;
		public const MOVE:Number = l++;
		public const DASH_WEAK:Number = l++;
		public const DASH_STRONG:Number = l++;
		
		public  const STILL_IMAGE:Image = new Image(Assets.getTexture("DummySprite"));
		public  const DASH_STRONG_IMAGE:Image = new Image(Assets.getTexture("DashStrong"));
		public  const DASH_WEAK_IMAGE:Image = new Image(Assets.getTexture("DashWeak"));
		
		public  const STILL_IMAGE_GHOST:Image = new Image(Assets.getTexture("hero_still_ghost"));
		public  const DASH_STRONG_IMAGE_GHOST:Image = new Image(Assets.getTexture("hero_strong_ghost"));
		public  const DASH_WEAK_IMAGE_GHOST:Image = new Image(Assets.getTexture("hero_quick_ghost"));
		
		
		public function Player(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
			
			super(name, params);
//			_maxSpeed = params.speed;
			_view = STILL_IMAGE;
			_width = 1;
			_height = 1;
		
		}
		
		public function get zenModifier():Number
		{
			return _zenModifier;
		}

		public function set zenModifier(value:Number):void
		{
			_zenModifier = value;
		}

		public function get zen():Number
		{
			return _zen;
		}

		public function set zen(value:Number):void
		{
			_zen = value;
		}

		public function get zenRegen():Number
		{
			return _zenRegen;
		}

		public function set zenRegen(value:Number):void
		{
			_zenRegen = value;
		}

		public function get state():Number
		{
			return _state;
		}

		public function set state(value:Number):void
		{
			_state = value;
			switch(_state){
				case STILL:
					_view = STILL_IMAGE;
					break;
				case DASH_WEAK:
					_view = DASH_WEAK_IMAGE;
					break;
				case DASH_STRONG:
					_view = DASH_STRONG_IMAGE;
					break;
			}
		}

		public function get currentSpeed():Number
		{
			return _currentSpeed;
		}

		public function set currentSpeed(value:Number):void
		{
			_currentSpeed = value;
		}

		public function get minSpeed():Number
		{
			return _minSpeed;
		}

		public function set minSpeed(value:Number):void
		{
			_minSpeed = value;
		}

		public function get maxSpeed():Number
		{
			return _maxSpeed;
		}

		public function set maxSpeed(value:Number):void
		{
			_maxSpeed = value;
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
			_bodyDef.angle = _rotation;
			_bodyDef.fixedRotation = true;
			_bodyDef.allowSleep = false;
			//			_bodyDef.fixedRotation = true;
			//			_bodyDef.allowSleep = false;
			
//			_sword_bDef = new b2BodyDef();
//			_sword_bDef.type = b2Body.b2_dynamicBody;
//			_sword_bDef.position = new b2Vec2(_x, _y);
//			_sword_bDef.angle = _rotation;
//			
//			_hand_bDef = new b2BodyDef();
//			_hand_bDef.type = b2Body.b2_dynamicBody;
//			_hand_bDef.position = new b2Vec2(_x, _y);
//			_hand_bDef.angle = _rotation;
			
		}
		
		override protected function createBody():void{
			
			super.createBody();
			
//			_sword_body = _box2D.world.CreateBody(_sword_bDef) as b2Body;
//			_hand_body = _box2D.world.CreateBody(_hand_bDef) as b2Body;
		}
		
		
		override protected function createShape():void{
			
			var shape:b2PolygonShape = new b2PolygonShape();
			var radius:Number = 1;
			var vertices:Vector.<b2Vec2> = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0,0));
			for (var i:int = 0; i < 18; i++) {
				var angle:Number = i/16 * 2*Math.PI;
				vertices.push(new b2Vec2( radius * Math.cos(angle), radius * Math.sin(angle) ));
			}
			shape.SetAsVector(vertices,18);//SetAsOrientedBox(1.6,.25,new b2Vec2(-1,-1));
			
//			shape.SetAsOrientedBox(
//				_width*collisionForgiveness,
//				_height*collisionForgiveness,
//				new b2Vec2(.5,.08));
			_shape = shape;
			
//			var sword_shape:b2PolygonShape = new b2PolygonShape();
//			sword_shape.SetAsOrientedBox(1.6,.25,new b2Vec2(-1,-1));
//			_sword_shape = sword_shape;
//			
//			var hand_shape:b2PolygonShape = new b2PolygonShape();
//			hand_shape.SetAsOrientedBox(.25,.25,new b2Vec2(.5,-1));
//			_hand_shape = hand_shape;
			
		}
		
		override protected function defineFixture():void{
				
			super.defineFixture();
			_fixtureDef.friction = 0;
			_fixtureDef.restitution = 0;
//			
//			_sword_fDef = new b2FixtureDef();
//			_sword_fDef.shape = _sword_shape;
//			_sword_fDef.density = 1;
//			_sword_fDef.friction = 0.6;
//			
//			_hand_fDef = new b2FixtureDef();
//			_hand_fDef.shape = _hand_shape;
//			_hand_fDef.density = 1;
//			_hand_fDef.friction = 0.6;
			
			//_fixtureDef.filter.categoryBits = PhysicsCollisionCategories.Get("GoodGuys");
			//_fixtureDef.filter.maskBits = PhysicsCollisionCategories.GetAll();
		
		}
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			_fixture = _body.CreateFixture(_fixtureDef);
//			_sword_fixture = body.CreateFixture(_sword_fDef);
//			_hand_fixture = body.CreateFixture(_hand_fDef);
			
		}
		
		override protected function defineJoint():void{
		
//			_swordToHand_jointDef = new b2RevoluteJointDef();
//			_swordToHand_jointDef.bodyA = _hand_body;
//			_swordToHand_jointDef.bodyB = _sword_body;
//			_swordToHand_jointDef.lowerAngle = -0.5 * Math.PI; // -90 degrees 
//			_swordToHand_jointDef.lowerAngle =  0.25 * Math.PI; // 45 degrees 
//			_swordToHand_jointDef.enableMotor = true;
//			_swordToHand_jointDef.maxMotorTorque = 6
//			_swordToHand_jointDef.motorSpeed = 5;
//			_swordToHand_jointDef.Initialize(_hand_body,_sword_body, new b2Vec2(0,0));
//			_swordToHand_jointDef.localAnchorA.Set(0,0);
//			_swordToHand_jointDef.localAnchorB.Set(1,1);
//			
//			_handToBody_jointDef = new b2RevoluteJointDef();
//			_handToBody_jointDef.bodyA = _hand_body;
//			_handToBody_jointDef.bodyB = _body;
//			_handToBody_jointDef.lowerAngle = -0.5 * Math.PI; // -90 degrees 
//			_handToBody_jointDef.lowerAngle =  0.25 * Math.PI; // 45 degrees 
//			_handToBody_jointDef.enableMotor = true;
//			_handToBody_jointDef.maxMotorTorque = 6
//			_handToBody_jointDef.motorSpeed = 0;
//			_handToBody_jointDef.localAnchorA.Set(0,0);
//			_handToBody_jointDef.localAnchorB.Set(1,1);
		}
		
		
		override protected function createJoint():void{
			
			super.createJoint();
			
			
			
//			_swordToHand_joint = _box2D.world.CreateJoint(_swordToHand_jointDef) as b2RevoluteJoint;
//			_swordToHand_joint.SetUserData(this);
			
//			_handToBody_joint = _box2D.world.CreateJoint(_handToBody_jointDef) as b2RevoluteJoint;
//			_handToBody_joint.SetUserData(this);
			
		}
		
		override public function handleBeginContact(contact:b2Contact):void{}
		override public function handleEndContact(contact:b2Contact):void{}
		override public function handlePostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{}
		override public function handlePreSolve(contact:b2Contact, oldManifold:b2Manifold):void{}
		
		public function attack(type:String):void
		{
//			trace("enter" );
//			_sword_body.ApplyTorque(.2);
//			switch(attack){
//				case "dash":
//					_sword_body.ApplyTorque(.2);
//					trace("dash!");
//					break;
//			}
			
		}
		
		public function updateZen():void
		{
			zen+=zenRegen*zenModifier;
			if(zen>100)
				zen=100;
		}
	}
	
	
}