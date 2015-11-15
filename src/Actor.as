package
{
	import flash.events.Event;
	import flash.events.TimerEvent;
	import flash.utils.Timer;
	
	import Box2D.Dynamics.b2Fixture;
	
	import citrus.objects.Box2DPhysicsObject;
	import citrus.view.starlingview.AnimationSequence;

	public class Actor extends Box2DPhysicsObject
	{
		protected var _state:int = 0;
		protected var healthRegenTimer:Timer;
		protected var _currentHealth:int;
		protected var _maxHealth:int;
		protected var _healthRegen:Number = 0;
		protected var _healing:Number = 1;			//modifiers if < 1 will mitigate effects
		protected var _attack:Number = 1;			// if > 1 will increase effects
		protected var _defense:Number = 1;			// if < 0 will cause inverse effect
		protected var _active:b2Fixture;
		protected var _allianceCategory:uint = BDVars.NONE_MASK;		//the category of this actor
		protected var _allianceMask:uint = BDVars.NONE_MASK;			//categories this actor will not attack
		protected var _scheduledForDeath:Boolean;
		protected var _healingTimer:Number = 0;
		protected var _healingMultiplier:Number = 0;
		
		public function Actor(name:String, params:Object=null)
		{
			params.group = 50;
			super(name, params);
			registration = "center";
			_maxHealth = params.maxHealth;
			_currentHealth = _maxHealth;
			_healthRegen = params.healthRegen;
			_healingTimer = params.healingTimer;
			_healingMultiplier = params.healingMultiplier;		
			//trace(name);
			
			//only healing enemies have this bonus
			if(_healingTimer>0){
				healthRegenTimer = new Timer(_healingTimer,1);
				healthRegenTimer.addEventListener(TimerEvent.TIMER,onHurtTimer);
				healthRegenTimer.start()
			}
			
			//set view
			_view = Assets.getView(name);	
			
			(_view as AnimationSequence).onAnimationComplete.add(onAnimationComplete);
		}
		
		protected function onHurtTimer(event:Event):void
		{
			_healing = _healingMultiplier;
		}		

		public function updateHealth(timeDelta:Number):void{
			_currentHealth += _healing*_healthRegen;//*timeDelta;
			if(currentHealth>maxHealth)
				currentHealth=maxHealth;
			if(currentHealth<=0)
				startDeathAnimation();
		}
		
		protected function onAnimationComplete(animation:String):void
		{
			//trace(name,"'s ", animation ,"animation just completed.");
			if(animation==name+Assets.DIE){
				scheduledForDeath=true;
//				controlsEnabled = false;
			}				
		}	
		
		override public function update(timeDelta:Number):void{
			super.update(timeDelta);
			updateHealth(timeDelta);
		}
		
		protected function startDeathAnimation():void
		{
			scheduledForDeath = true;
			animation = name+Assets.DIE;
		}
		
		public function get healing():int
		{
			return _healing;
		}
		
		public function set healing(value:int):void
		{
			_healing = value;
		}
		
		public function get currentHealth():int
		{
			return _currentHealth;
		}

		public function set currentHealth(value:int):void
		{
			_currentHealth = value;
		}

		public function get state():int
		{
			return _state;
		}

		public function set state(value:int):void
		{
			_state = value;
		}

		public function get allianceCategory():uint
		{
			return _allianceCategory;
		}

		public function set allianceCategory(value:uint):void
		{
			_allianceCategory = value;
		}

		public function get allianceMask():uint
		{
			return _allianceMask;
		}

		public function set allianceMask(value:uint):void
		{
			_allianceMask = value;
		}

		public function get active():b2Fixture
		{
			return _active;
		}

		public function set active(value:b2Fixture):void
		{
			_active = value;
		}

		public function get attack():int
		{
			return _attack;
		}

		public function set defense(value:int):void
		{
			_defense = value;
		}

		public function get defense():int
		{
			return _defense;
		}
		
		public function set attack(value:int):void
		{
			_attack = value;
		}
	
		public function get maxHealth():int
		{
			return _maxHealth;
		}

		public function set maxHealth(value:int):void
		{
			_maxHealth = value;
		}

		public static function mixActors(a1:Actor, a2:Actor):void{
			
			if(!a1)
				return;
			if(!a2)
				return;
			
			//don't collide things that are dead
			if(a1.scheduledForDeath || a2.scheduledForDeath)
				return;
			
			var s1:Object = a1.active.GetUserData();
			var s2:Object = a2.active.GetUserData();
			
			if(!s1)
				return;
			if(!s2)
				return;
			
			var temp:Number;
			
			//if a2 is not allies with a1, deal damage
			if(a2.allianceMask != a1.allianceCategory){
				//check if hit should register based on states
				if(a2.state==s2.state){
					temp =  (s1.vulnerability*a1.defense)*(s2.damage*a2.attack);	//settle damage to a1
					//trace(s2.name + " deals " + temp + " damage to " + s1.name);
					a1.hurt(temp);
					
					
					temp = (s2.vulnerability*a2.defense)*(s2.recoil*a2.attack);	//apply recoil to a2
					a2.hurt(temp);
					//trace(s2.name + " suffers " + temp + " in recoil!");
				}
			}
			
			//if a1 is not allies with a2, deal damage
			if(a1.allianceMask != a2.allianceCategory)
				//check if hit should register based on states
				if(a1.state==s1.state){
					temp = (s2.vulnerability*a2.defense)*(s1.damage*a1.attack);	//settle damage to a2
					a2.hurt(temp);
					//trace(s1.name + " deals " + temp + " damage to " + s2.name);
					
					temp =(s1.vulnerability*a1.defense)*(s1.recoil*a1.attack);	//apply recoil to a1
					a1.hurt(temp);
					//trace("" + s1.name + " suffers " + temp + " in recoil!" );
				}
		}

		public function get healthRegen():int
		{
			return _healthRegen;
		}

		public function set healthRegen(value:int):void
		{
			_healthRegen = value;
		}

		public function get scheduledForDeath():Boolean
		{
			return _scheduledForDeath;
		}

		public function set scheduledForDeath(value:Boolean):void
		{
			_scheduledForDeath = value;
		}

		public function hurt(temp:Number):void
		{
			if(temp>0){
				currentHealth-=temp;
				healing = 1;
				if(healthRegenTimer){
					healthRegenTimer.reset();
					healthRegenTimer.start();
				}
			}
			
		}
		
		public function reset():void{
			_scheduledForDeath = false;
			animation = name+Assets.IDLE;
		}
		
		override public function destroy():void{
			super.destroy();
			
			if(healthRegenTimer)
				healthRegenTimer.removeEventListener(TimerEvent.TIMER,onHurtTimer);
			
		}
	}
}