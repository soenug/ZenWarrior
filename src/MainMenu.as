package
{
	import starling.display.Image;
	import starling.display.Sprite;
	import starling.events.Event;
	
	public class MainMenu extends Sprite
	{
		private var screenMode:String;
		public function MainMenu()
		{	
			this.visible = false;
			this.addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		}
		
		/**
		 * On added to stage. 
		 * @param event
		 * 
		 */
		private function onAddedToStage(event:Event):void
		{
			this.removeEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
			drawScreen();
		}
		
		/**
		 * Draw all the screen elements. 
		 * 
		 */
		private function drawScreen():void
		{
			
			addChild(new Image(Assets.getTexture("MenuBg")));
		}
		
		/**
		 * Initialize welcome screen. 
		 * 
		 */
		public function initialize():void
		{
			disposeTemporarily();
			
			this.visible = true;
			
			// If not coming from about, restart playing background music.
//			if (screenMode != "about")
//			{
//				if (!Sounds.muted) Sounds.sndBgMain.play(0, 999);
//			}
			
			screenMode = "welcome";
			
//			hero.visible = true;
//			playBtn.visible = true;
//			aboutBtn.visible = true;
//			
//			aboutText.visible = false;
//			hsharmaBtn.visible = false;
//			starlingBtn.visible = false;
//			backBtn.visible = false;
//			
//			hero.x = -hero.width;
//			hero.y = 100;
//			
//			tween_hero = new Tween(hero, 4, Transitions.EASE_OUT);
//			tween_hero.animate("x", 80);
//			Starling.juggler.add(tween_hero);
			
//			this.addEventListener(Event.ENTER_FRAME, floatingAnimation);
		}
		
		/**
		 * Dispose objects temporarily. 
		 * 
		 */
		public function disposeTemporarily():void
		{
			this.visible = false;
			
//			if (this.hasEventListener(Event.ENTER_FRAME)) this.removeEventListener(Event.ENTER_FRAME, floatingAnimation);
//			
//			if (screenMode != "about") SoundMixer.stopAll();
		}
	}
}