s=open('/tmp/claude-0/site/template.html').read()
for p,k in [('part_props.js','PROPS'),('part_pose.js','POSE'),('part_more.js','MORE'),('part_fish.js','FISH'),('part_tick.js','TICK')]:
  s=s.replace(f"/*@@{k}@@*/",open('/tmp/claude-0/site/'+p).read().rstrip('\n'))
open('/tmp/claude-0/site/index.html','w').write(s)
