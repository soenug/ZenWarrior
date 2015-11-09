package
{
	
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2FixtureDef;
	
	import citrus.objects.Box2DPhysicsObject;
	import citrus.physics.box2d.Box2D;
	
	public class Box extends Actor
	{
		public function Box(name:String, params:Object=null)
		{
			super(name, params);
		}
		
		override protected function defineBody():void{
			
			_bodyDef = new b2BodyDef();
			_bodyDef.position = new b2Vec2(_x,_y);
			_bodyDef.type =  b2Body.b2_dynamicBody;
			_bodyDef.fixedRotation = true;
			_bodyDef.linearDamping = 5;
		}
		
		override protected function createShape():void{
			var shape:b2PolygonShape = new b2PolygonShape();
			shape.SetAsBox(_width, _height);
			_shape = shape;
		}
	}
}