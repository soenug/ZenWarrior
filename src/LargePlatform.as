package
{
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.geom.Matrix;
	import flash.geom.Rectangle;
	
	import Box2D.Collision.Shapes.b2CircleShape;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2World;
	
	import starling.display.Image;
	import starling.display.Sprite;
	import starling.textures.Texture;

	public class LargePlatform extends Ground
	{
		public var bmpData:BitmapData;
		private var texture:Texture;
		
	
		public function LargePlatform(name:String, params:Object=null, oBody:Object=null)
		{
			super(name, params, oBody);
			this.registration = "center";
			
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
			
			//create a shape for drawing
			var sprite:Shape = new Shape();
//			sprite.graphics.lineStyle(2,0xFF0000);
			sprite.graphics.beginFill(0x888888);
			var path:Vector.<Number> = new Vector.<Number>();
			var commands:Vector.<int> = new Vector.<int>();
			//------------------------------------------------------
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
				
					
					//add the vertices to path
//					commands.push(1);
//					path.push(vVertices[0].x*30,vVertices[0].y*30);
					var scale:Number = 30;
					sprite.graphics.moveTo(vVertices[0].x*scale,vVertices[0].y*scale);
					for each(var vector:b2Vec2 in vVertices){
						sprite.graphics.lineTo(vector.x*scale,vector.y*scale);
//						path.push(vector.x*30,vector.y*30);
//						trace(vector.x*30,vector.y*30);
//						commands.push(2);
					}
//					path.push(vVertices[0].x*30,vVertices[0].y*30);
//					commands.push(2);
					
					sprite.graphics.lineTo(vVertices[0].x*scale,vVertices[0].y*scale);
					//remove the last command
					
					
			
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

//			trace(sprite.width,sprite.height);
			
			//do view = sprite>bmp>texture>image 
			bmpData = new BitmapData(sprite.width, sprite.height, true, 0x000000);
			var bounds:Rectangle = sprite.getBounds(sprite);

			bmpData.draw(sprite, new Matrix( 1, 0, 0, 1, - bounds.x, - bounds.y ));
//			trace("bmpdata",bmpData.width,bmpData.height);

			var texture:Texture = Texture.fromBitmapData(bmpData);
			var image:Image = new Image(texture);
			
			_view = image ;
			Assets.BMPData.push({item:this,value:bmpData});
			
			var spriteCenter:b2Vec2 = new b2Vec2(sprite.width/2,sprite.height/2);
			this.offsetX = (bounds.x+bounds.width/2);//17;
			this.offsetY = (bounds.y+bounds.height/2);
//			trace(offsetX,offsetY);
		
			
		}
		
//		override public function update(timeDelta:Number):void{
//			super.update(timeDelta);
//			trace("update...",this.ID);
//			if(!texture){
//				trace("creating view...");
//				texture = Texture.fromBitmapData(bmpData);
//				var image:Image = new Image(texture);
//				
//				_view = image ;
//			}
//		}
	
	}
}