      *..................................................................*
      *.dar ejareh be sharte tamlik va moshakhasat noe amval soal shavad.*
      *.va code 1 ya 2 dar tl02f46 zadeh shavad.                        .*
      *... barname marbot be shobe                                      .*
      *... started:73/6/29  ended:73/7/13 last change:87/09/16          .*
      *... Dar Tarikh 89/01/23 Shorute Marbut Be JoaleKoli Comment Shod .*
      *Taghir Marboot Be Morabehe Tabsareyi Dar 000415 Ezafe Shod.RASTA..*
      *-------------
       ID  DIVISION.
       program-id.  TAS01A1.
       author.      GHOBADI.

      *----------------------
       ENVIRONMENT  DIVISION.
       input-output section.
       file-control.

           select TmpAghsat assign to disk                     
           organization         is indexed
           access        mode   is dynamic
           record        key    is TAkey 
           alternate record key is Tnoa-ghar0  duplicates
           file          status is TAstatus.      

           select aghsat assign to disk
           organization         is  indexed
           access        mode   is  dynamic
           record        key    is  Akey
           alternate     record key is akcod-ngh with duplicates
           file          status is  Astatus.
      *------------------
	  
     * به دلیل مسائل سازمانی انتشار کامل کد کوبول بصورت عمومی امکان پذیر نیست 