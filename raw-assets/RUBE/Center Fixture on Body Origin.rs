body[] bs = sb();

for (uint i = 0; i < bs.length; i++) {
   body b = bs[i];

   // Move the body to desired location
   vec2 oldPos = b.pos;
   b.setPosition( b.getWorldCenter() ); // CoM. Change as necessary

   // Move all fixtures in the reverse direction
   vec2 toMove = oldPos - b.pos;
   fixture[] fs = b.getFixtures();
   for (uint k = 0; k < fs.length; k++) {
      fixture f = fs[k];
      translate( f.getVertices(), toMove );
   }
}