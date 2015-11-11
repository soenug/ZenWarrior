package
{
	import flash.display.BitmapData;
	import flash.display.Shape;
	
	import Box2D.Collision.Shapes.b2CircleShape;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2World;
	
	import starling.display.Image;
	import starling.textures.Texture;

	public class LargePlatform extends Ground
	{
		public function LargePlatform(name:String, params:Object=null, oBody:Object=null)
		{
			super(name, params, oBody);
		}
		
		override public function addPhysics():void {
			
			if (!_box2D)
				throw new Error("Cannot create a Box2DPhysicsObject when a Box2D object has not been added to the state.");
			
			defineBody();
			createBody();
			createShape();
			defineFixture();
			createFixture();
			defineJoint();
			createJoint();
//			addView();
		}
		
		override protected function defineFixture():void 
		{
			//-------------------------------------------------------
			super.defineFixture();
			//-------------------------------------------------------
			var oFixture:Object;
			var shape:b2Shape;
			var max:int = oBody.fixture.length;
			//-------------------------------------------------------
			for ( var i:int = 0; i < max; i++ ) 
			{
				oFixture = oBody.fixture[i];
				//---------------------------------------------------
				_fixtureDef.density   = oFixture.density;
				_fixtureDef.friction  = oFixture.friction;
				_fixtureDef.filter.categoryBits = BDVars.PLATFORM_MASK;
				_fixtureDef.filter.maskBits = BDVars.PLAYER_MASK;
				//---------------------------------------------------
				if ( oFixture.restitution ) _fixtureDef.restitution = oFixture.restitution;
				if ( oFixture.sensor )      _fixtureDef.isSensor    = oFixture.sensor;
				//---------------------------------------------------
				if ( oFixture["filter-categoryBits"] ) _fixtureDef.filter.categoryBits = oFixture["filter-categoryBits"];
				if ( oFixture["filter-groupIndex"] )   _fixtureDef.filter.groupIndex   = oFixture["filter-groupIndex"];
				if ( oFixture["filter-maskBits"] )     _fixtureDef.filter.maskBits     = oFixture["filter-maskBits"];
				//---------------------------------------------------
				if ( oFixture.polygon )
				{
					shape                         = new b2PolygonShape();
					var vVertices:Vector.<b2Vec2> = createVertices( oFixture.polygon.vertices );
					//-----------------------------------------------
					
					//create the path for drawing the sprite
					var path:Vector.<Number> = new Vector.<Number>();
					var commands:Vector.<int> = new Vector.<int>();
					for each(var vector:b2Vec2 in vVertices){
						path.push(vector.x*30);
						path.push(vector.y*30);
						commands.push(2);
					}
					
					var sprite:Shape = new Shape();
					sprite.graphics.beginFill(0xFF0000);
					sprite.graphics.drawPath(commands,path);
					
					var bmpData:BitmapData = new BitmapData(sprite.width, sprite.height, true, 0x000000);
					bmpData.draw(sprite);
					
					var texture:Texture = Texture.fromBitmapData(bmpData);
					var image:Image = new Image(texture);
					_view = image;

					(shape as b2PolygonShape).SetAsVector( vVertices, vVertices.length );
					
				}
				else if ( oFixture.circle )
				{
					shape = new b2CircleShape( oFixture.circle.radius );	
					if( !(oFixture.circle.center is Number) ) (shape as b2CircleShape).SetLocalPosition( new b2Vec2( oFixture.circle.center.x, oFixture.circle.center.y ) );
				}
				else
				{
					throw( new Error( "Shape not included!" ) );
				}
				//---------------------------------------------------
				_fixtureDef.shape = shape;
				_body.CreateFixture( _fixtureDef );		
			}	
		}
	
	}
}