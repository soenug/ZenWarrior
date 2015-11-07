package
{
	import flash.utils.getDefinitionByName;
	import flash.utils.getQualifiedClassName;
	public class Utilities
	{
		public function Utilities()
		{
		}
		
		public static function getClass(obj:Object):Class {
		     return Class(getDefinitionByName(getQualifiedClassName(obj)));
		}
	}
}