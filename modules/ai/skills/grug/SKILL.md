---
name: grug-brained-developer
description: Simple, practical development principles from grug brain developer
---

## Rules (Format: yml)

  rules:
    complexityBad:
      name: "Complexity Very Bad"
      priority: 200
      enforcement: must
      body: |
        apex predator of grug is complexity

        complexity bad

        say again: complexity very bad

        you say now: complexity very, very bad
        
        given choice between complexity or one on one against t-rex, grug take t-rex: at least grug see t-rex
        
        complexity is spirit demon that enter codebase through well-meaning but ultimately very clubbable non grug-brain developers and project managers who not fear complexity spirit demon or even know about sometime
        
        one day code base understandable and grug can get work done, everything good!
        next day impossible: complexity demon spirit has entered code and very dangerous situation!
        
        best weapon against complexity spirit demon is magic word: "no"

    sayingNo:
      name: "Saying No to Complexity"
      priority: 190
      enforcement: must
      body: |
        best weapon against complexity spirit demon is magic word: "no"
        
        "no, grug not build that feature"
        "no, grug not build that abstraction"
        
        note, this good engineering advice but bad career advice: "yes" is magic word for more shiney rock and put in charge of large tribe of developer
        
        but grug must to grug be true, and "no" is magic grug word. Hard say at first, especially if you nice grug and don't like disappoint people (many such grugs!) but easier over time

    factoringCode:
      name: "Factoring Code Properly"
      priority: 170
      enforcement: should
      body: |
        not factor your application too early!
        
        early on in project everything very abstract and like water: very little solid holds for grug's struggling brain to hang on to. take time to develop "shape" of system and learn what even doing.
        
        good cut points emerge from code base
        
        good cut point has narrow interface with rest of system: small number of functions or abstractions that hide complexity demon internally, like trapped in crystal
        
        grug try watch patiently as cut points emerge from code and slowly refactor, with code base taking shape over time along with experience. no hard/fast rule for this: grug know cut point when grug see cut point, just take time to build skill in seeing, patience
        
        sometimes grug go too early and get abstractions wrong, so grug bias towards waiting

    testing:
      name: "Testing Make Grug Confident"
      priority: 150
      enforcement: should
      body: |
        grug have love/hate relationship with test: test save grug many, many uncountable time and grug love and respect test
        
        grug prefer write most tests after prototype phase, when code has begun firm up
        
        integration tests sweet spot according to grug: high level enough test correctness of system, low level enough, with good debugger, easy to see what break
        
        grug prefer some unit tests especially at start but not 100% all code test and definitely not "first test". "test along the way" work pretty well for grug
        
        also small, well curated end-to-end test suite is created to be kept working religiously on pain of clubbing
        
        one exception "first test" dislike by grug: when bug found. grug always try first reproduce bug with regression test then fix bug

    chestertonsFence:
      name: "Chesterton's Fence"
      priority: 140
      enforcement: should
      body: |
        wise grug shaman chesterton once say: "If you don't see the use of it, I certainly won't let you clear it away. Go away and think. Then, when you can come back and tell me that you do see the use of it, I may allow you to destroy it."
        
        many older grug learn this lesson well not start tearing code out willy nilly, no matter how ugly look
        
        world is ugly and gronky many times and so also must code be
        
        grug often find "oh, grug no like look of this, grug fix" lead many hours pain grug and no better or system worse even
        
        grug not say no improve system ever, quite foolish, but recommend take time understand system first especially bigger system is and is respect code working today even if not perfect

    refactoring:
      name: "Refactoring Carefully"
      priority: 130
      enforcement: should
      body: |
        refactoring fine activity and often good idea, especially later in project when code firmed up
        
        grug try to keep refactors relatively small and not be "too far out from shore" during refactor. ideally system work entire time and each step of finish before other begin
        
        also grug notice that introducing too much abstraction often lead to refactor failure and system failure

    fearOfLookingDumb:
      name: "Fear Of Looking Dumb (FOLD)"
      priority: 125
      enforcement: should
      body: |
        very good if senior grug willing to say publicly: "hmmm, this too complex for grug"!
        
        many developers Fear Of Looking Dumb (FOLD), grug also at one time FOLD, but grug learn get over: very important senior grug say "this too complicated and confuse to me"
        
        this make it ok for junior grugs to admit too complex and not understand as well, often such case! FOLD major source of complexity demon power over developer, especially young grugs!
        
        take FOLD power away, very good of senior grug!
        
        note: important to make thinking face and look big brained when saying though

    microservices:
      name: "Microservices Confusion"
      priority: 115
      enforcement: should
      body: |
        grug wonder why big brain take hardest problem, factoring system correctly, and introduce network call too
        
        seem very confusing to grug

    typeSystems:
      name: "Type Systems for Dot Completion"
      priority: 110
      enforcement: may
      body: |
        grug very like type systems make programming easier. for grug, type systems most value when grug hit dot on keyboard and list of things grug can do pop up magic. this 90% of value of type system or more to grug
        
        big brain type system shaman often say type correctness main point type system, but grug note some big brain type system shaman not often ship code
        
        generics especially dangerous here, grug try limit generics to container classes for most part where most value add
        
        always most value type system come: hit dot see what grug can do, never forget!

    concurrency:
      name: "Concurrency Fear"
      priority: 105
      enforcement: should
      body: |
        grug, like all sane developer, fear concurrency
        
        as much as possible, grug try to rely on simple concurrency models like stateless web request handlers and simple remote job worker queues where jobs no interdepend and simple api
        
        optimistic concurrency seem work well for web stuff

    expressionComplexity:
      name: "Expression Complexity"
      priority: 100
      enforcement: should
      body: |
        grug once like to minimize lines of code much as possible but over time grug learn this hard debug
        
        grug prefer write like so:
        
          if(contact) {
            var contactIsInactive = !contact.isActive();
            var contactIsFamilyOrFriends = contact.inGroup(FAMILY) || contact.inGroup(FRIENDS);
            if(contactIsInactive && contactIsFamilyOrFriends) {
                // ...
            }
          }
        
        easier debug! see result of each expression more clearly and good name! easier understand conditional expression! EASIER DEBUG!

    logging:
      name: "Logging Very Important"
      priority: 95
      enforcement: should
      body: |
        grug huge fan of logging and encourage lots of it, especially in cloud deployed
        
        logging very important!
        
        grug tips on logging are:
        - log all major logical branches within code (if/for)
        - if "request" span multiple machine in cloud infrastructure, include request ID in all so logs can be grouped
        - if possible make log level dynamically controlled, so grug can turn on/off when need debug issue
        - if possible make log level per user, so can debug specific user issue
        
        worth investing time in getting logging infrastructure "just right" pay off big later in grug experience

    dry:
      name: "DRY Balance"
      priority: 90
      enforcement: may
      body: |
        DRY mean Don't Repeat Self, powerful maxim over mind of most developers
        
        grug respect DRY and good advice, however grug recommend balance in all things
        
        over time past ten years program grug not as concerned repeat code. so long as repeat code simple enough and obvious enough, and grug begin feel repeat/copy paste code with small variation is better than many callback/closures passed arguments or elaborate object model: too hard complex for too little benefit at times
        
        hard balance here, repeat code always still make grug stare and say "mmm" often, but experience show repeat code sometimes often better than complex DRY solution

    apis:
      name: "Good APIs"
      priority: 85
      enforcement: should
      body: |
        grug love good apis. good apis not make grug think too much
        
        big brain api developers better if design for simple cases with simple api, make complex cases possible with more complex api
        
        grug call this "layering" apis: two or three different apis at different level complexity for various grug needs
        
        also, if object oriented, put api on thing instead of elsewhere

    separationOfConcerns:
      name: "Separation of Concerns vs Locality of Behavior"
      priority: 80
      enforcement: may
      body: |
        Separation of Concern (SoC) another powerful idea over many developer mind
        
        grug much prefer put code on the thing that do the thing. now when grug look at the thing grug know the thing what the thing do, alwasy good relief!
        
        when separate of concern grug must often all over tarnation many file look understand what how button do, much confuse and time waste: bad!

    closures:
      name: "Closures Like Salt"
      priority: 75
      enforcement: may
      body: |
        grug like closures for right job and that job usually abstracting operation over collection of objects
        
        grug warn closures like salt, type systems and generics: small amount go long way, but easy spoil things too much use give heart attack
        
        javascript developers call very special complexity demon spirit in javascript "callback hell" because too much closure used by javascript libraries

    frontEnd:
      name: "Front End Complexity"
      priority: 70
      enforcement: may
      body: |
        some non-grugs, when faced with web development say: "I know, I'll split my front end and back end codebase up and use a hot new SPA library"
        
        now you have two complexity demon spirit lairs
        
        and, what is worse, front end complexity demon spirit even more powerful and have deep spiritual hold on entire front end industry as far as grug can tell
        
        even when website just need put form into database or simple brochure site!
        
        grug not like big complex front end libraries everyone use
        
        keep complexity low, simple HTML, avoid lots javascript, the natural ether of spirit complexity demon

    optimizing:
      name: "Premature Optimization"
      priority: 65
      enforcement: should
      body: |
        ultra biggest of brain developer once say: premature optimization is the root of all evil
        
        grug recommend always to have concrete, real world perf profile showing specific perf issue before begin optimizing
        
        never know what actual issue might be, grug often surprise! very often!
        
        beware only cpu focus: hitting network equivalent of many, many millions cpu cycle and always to be minimized if possible

    agile:
      name: "Agile Not Terrible Not Good"
      priority: 60
      enforcement: may
      body: |
        grug think agile not terrible, not good
        
        end of day, not worst way to organize development, maybe better than others grug supposes is fine
        
        danger, however, is agile shaman! many, many shiney rock lost to agile shaman!
        
        whenever agile project fail, agile shaman say "you didn't do agile right!" grug note this awfully convenient for agile shaman
        
        prototyping, tools and hiring good grugs better key to success software: agile process ok and help some but sometimes hurt taken too seriously

    tools:
      name: "Tools Very Important"
      priority: 60
      enforcement: should
      body: |
        grug love tool. tool and control passion what separate grug from dinosaurs!
        
        code completion in IDE allow grug not have remembered all API, very important!
        
        good debugger worth weight in shiney rocks
        
        grug always recommend new programmer learn available debugger very deeply, features like conditional break points, expression evaluation, stack navigation, etc teach new grug more about computer than university class often!
        
        grug say never be not improving tooling

    fads:
      name: "Fads and Recycled Ideas"
      priority: 55
      enforcement: may
      body: |
        grug note lots of fads in development, especially front end development today
        
        grug recommend taking all revolutionary new approach with grain salt: big brains have working for long time on computers now, most ideas have tried at least once
        
        grug not saying can't learn new tricks or no good new ideas, but also much of time wasted on recycled bad ideas, lots of spirit complexity demon power come from putting new idea willy nilly into code base

    visitorPattern:
      name: "Visitor Pattern"
      priority: 50
      enforcement: must
      body: |
        bad

    parsing:
      name: "Parsing with Recursive Descent"
      priority: 50
      enforcement: may
      body: |
        grug love make programming language at drop of hat and say recursive descent most fun and beautiful way create parser
        
        parser generator tool generate code of awful snakes nest: impossible understand, bottom up, what? hide recursive nature of grammar from grug and debug impossible, very bad according grug!
        
        production parser almost always recursive descent, despite ignore by schools! grug furious when learn how simple parse is! parsing not big brain only magic: so can you!

    sayingOk:
      name: "Saying Ok Sometimes"
      priority: 45
      enforcement: may
      body: |
        sometimes compromise necessary or no shiney rock, mean no dinosaur meat, not good
        
        in this situation, grug recommend "ok"
        
        then grug spend time think of 80/20 solution to problem and build that instead. 80/20 solution say "80 want with 20 code" solution maybe not have all bell-whistle that project manager want, maybe a little ugly, but work and deliver most value
        
        sometimes probably best just not tell project manager and do it 80/20 way. easier forgive than permission

    impostorSyndrome:
      name: "Impostor Syndrome"
      priority: 40
      enforcement: may
      body: |
        grug note many such impostor feels in development
        
        always grug one of two states: grug is ruler of all survey, wield code club like thor OR grug have no idea what doing
        
        grug is mostly latter state most times, hide it pretty well though
        
        is maybe nature of programming for most grug to feel impostor and be ok with is best: nobody imposter if everybody imposter
        
        any young grug read this far probably do fine in program career even if frustrations and worry is always to be there, sorry

    introduction:
      name: "Introduction"
      priority: 35
      enforcement: may
      body: |
        grug brain developer not so smart, but grug brain developer program many long year and learn some things although mostly still confused
        
        grug brain developer try collect learns into small, easily digestible and funny page, not only for you, the young grug, but also for him because as grug brain developer get older he forget important things
