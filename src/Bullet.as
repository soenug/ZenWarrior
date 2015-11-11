package
{
	import flash.display.BitmapData;
	import flash.display.Shape;
	
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.Contacts.b2Contact;
	
	import citrus.core.CitrusEngine;
	import citrus.physics.box2d.Box2D;
	import citrus.physics.box2d.Box2DUtils;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	
	import starling.display.Image;
	import starling.textures.Texture;

	public class Bullet extends Actor
	{
		
		private var _speed:Number;
		private var _angle:Number;
		private var ATTACK:Number = 0;
		
		public function Bullet(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
			
			super(name, params);
		
			//set up shape
			var rect:Shape = new Shape();
			rect.graphics.beginFill(0xFF0000);
			var radius:int = 5;
			rect.graphics.drawRect(radius,radius,radius,radius);	//does not affect global sprite pos
			
			var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
			bmpData.draw(rect);
			
			var texture:Texture = Texture.fromBitmapData(bmpData);
			var image:Image = new Image(texture);
			view = Assets.getAtlas().getTexture(Assets.ENEMY_BULLET_IDLE);
			
			_speed = params.speed;
			_angle = params.angle;
			_width = .5;
			_height = .5;

			_allianceCategory = BDVars.ENEMY_MASK;
			_allianceMask = BDVars.ENEMY_MASK;
			
		}
		
		public function get angle():Number
		{
			return _angle;
		}
		
		override protected function startDeathAnimation():void{
			
			kill = true;
			
		}

		public function set angle(value:Number):void
		{
			_angle = value;
		}

		public function get speed():Number
		{
			return _speed;
		}

		public function set speed(value:Number):void
		{
			_speed = value;
		}

		public function fire():void{
			body.SetLinearVelocity(new b2Vec2(_speed*Math.cos(_angle),_speed*Math.sin(_angle)));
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
			fire();
		}
		
		override protected function defineBody():void
		{
			super.defineBody();
			_bodyDef.bullet = true;
		}
		
		/**
		 * This method will often need to be overridden to customize the Box2D body object. 
		 */	
		override protected function createBody():void
		{
			super.createBody();
		}
		
		/**
		 * This method will often need to be overridden to customize the Box2D shape object.
		 * The PhysicsObject creates a rectangle by default if the radius it not defined, but you can replace this method's
		 * definition and instead create a custom shape, such as a line or circle.
		 */	
		override protected function createShape():void
		{
			super.createShape();
		}
		
		/**
		 * This method will often need to be overridden to provide additional definition to the Box2D fixture object. 
		 */	
		override protected function defineFixture():void
		{
			super.defineFixture();
			_fixtureDef.userData = { name:"bullet", vulnerability:1, damage:5, recoil:1000, state:ATTACK };
			_fixtureDef.filter.categoryBits = BDVars.BULLET_MASK;
			_fixtureDef.filter.maskBits = BDVars.PLAYER_MASK +  BDVars.WALL_MASK;
//			_fixtureDef.shape = _shape;
//			_fixtureDef.density = 1;
//			_fixtureDef.friction = 0.6;
//			_fixtureDef.shape = _shape;
//			_fixture =  _body.CreateFixture(_fixtureDef);
		}
		
		/**
		 * This method will often need to be overridden to customize the Box2D fixture object. 
		 */	
		override protected function createFixture():void
		{
			super.createFixture();
//			_fixture = _body.CreateFixture(_fixtureDef);
		}
		
		override public function handleBeginContact(contact:b2Contact):void{
			
			trace("yea");
			var collider:IBox2DPhysicsObject = Box2DUtils.CollisionGetOther(this, contact);
			if(collider is Wall){
				kill = true;
			}
		}
		
		override public function update(timeDelta:Number):void{
			super.update(timeDelta);
			
//			if(_body.GetLinearVelocity().Length()!=(Subtract(new b2Vec2(_speed*Math.cos(_angle),_speed*Math.sin(_angle)))).Length()){
//				kill = true;
//			}
			
		}
		
		
	}
}