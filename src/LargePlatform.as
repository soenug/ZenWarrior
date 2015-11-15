package
{
	import flash.geom.Matrix;
	import flash.geom.Rectangle;
	
	import Box2D.Collision.Shapes.b2CircleShape;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Vec2;
	
	import starling.display.Image;
	import starling.display.Shape;
	import starling.display.materials.FlatColorMaterial;
	import starling.textures.Texture;

	public class LargePlatform extends Ground
	{
	
		private var rotationVal:Number;
		
		public function LargePlatform(name:String, params:Object=null, oBody:Object=null)
		{
//			this.rotation = 0;
			super(name, params, oBody);
//			trace(name);
		
//			this.registration = "center";
//			rotation = 0;
			rotationVal = params.rotation;
			trace(rotationVal);
//			trace(params.rotation);
			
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
//			rotation = rotationVal;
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
		
			var minP:b2Vec2 = new b2Vec2(0,0);
			var maxP:b2Vec2 = new b2Vec2(0,0);
			var path:Vector.<Number> = new Vector.<Number>();
			var commands:Vector.<int> = new Vector.<int>();
			var allVertices:Vector.<Vector.<b2Vec2>> = new Vector.<Vector.<b2Vec2>>();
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
					commands.push(1);
					path.push(vVertices[0].x*30,vVertices[0].y*30);
					var scale:Number = 30;
//					sprite.graphics.moveTo(vVertices[0].x*scale,vVertices[0].y*scale);
					allVertices.push(vVertices);
					for each(var vector:b2Vec2 in vVertices){
						if(vector.x*30>maxP.x){
							maxP.x = vector.x*30;
						}
						if(vector.y*30>maxP.y){
							maxP.y = vector.y*30;
						}
						if(vector.x*30<minP.x){
							minP.x = vector.x*30;
						}
						if(vector.y*30<minP.y){
							minP.y = vector.y*30;
						}
//						sprite.graphics.lineTo(vector.x*scale,vector.y*scale);
						path.push(vector.x*30,vector.y*30);
//						trace(vector.x*30,vector.y*30);
						commands.push(2);
	
					}
//					allVertices.push(vVertices[0]);
					path.push(vVertices[0].x*30,vVertices[0].y*30);
					commands.push(2);
					
//					sprite.graphics.lineTo(vVertices[0].x*scale,vVertices[0].y*scale);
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

			var texture:Texture = Assets.getAtlas().getTexture("platform"+"0000");
			
			sprite.graphics.lineStyle(5,0xFF0000);
			trace((- minP.x + maxP.x),(- minP.y + maxP.y));
	
			for each(var vert:Vector.<b2Vec2> in allVertices){
				sprite.graphics.beginMaterialFill(Assets.GRAY_COLOR_MATERIAL);
				sprite.graphics.moveTo(vert[vert.length-1].x*30,vert[vert.length-1].y*30);
				for(var i:int = 0 ; i < vert.length; i++){
					
					var v:b2Vec2 = vert[i];
					sprite.graphics.lineTo(v.x*30,v.y*30);
					
				}
				sprite.graphics.lineTo(vert[0].x*30,vert[0].y*30);
				sprite.graphics.endFill();
			}
			
//			sprite.graphics.drawRect(
//				minP.x
//				,minP.y
//				,maxP.x-minP.x
//				,maxP.y-minP.y);
			
			
//			sprite.graphics.beginFill(0x00FF00);
//			sprite.graphics.drawCircle(0,0,100);
//			sprite.graphics.endFill();
			
			
//			sprite.graphics.lineStyle(25,0x0000FF);
//			sprite.graphics.moveTo(0,0);
//			sprite.graphics.lineTo(,0);
//			sprite.graphics.moveTo(0,0);
//			sprite.graphics.lineTo(0,((- minP.y + maxP.y)/2));
			
//			sprite.graphics.lineStyle(50,0xFF00FF);
//			sprite.graphics.moveTo(0,0);
//			sprite.graphics.lineTo(_body.GetWorldCenter().x*30,_body.GetWorldCenter().y*30);	
//			sprite.graphics.moveTo(0,0);
//			sprite.graphics.lineTo(0,((- minP.y + maxP.y)/2)*Math.sin(rotationVal));	
			
			_view = sprite;
			
//			this.offsetX = (- minP.x + maxP.x)/2;
//			this.offsetY = ((- minP.y + maxP.y)/2);
			this.offsetX = ((- minP.x + maxP.x)/2)*Math.cos(rotationVal) + ((- minP.y + maxP.y)/2)*Math.sin(rotationVal);//- ((- minP.y + maxP.y))*Math.sin(rotationVal);
			this.offsetY = ((- minP.x + maxP.x)/2)*Math.cos(rotationVal) - ((- minP.y + maxP.y)/2)*Math.sin(rotationVal);
//			this.rotation = 0;
//			this.offsetX = ((- minP.x + maxP.x));//17;
//			this.offsetY = ((- minP.y + maxP.y));

		}
	
	}
}