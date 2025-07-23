import 'dart:async';

import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'hymnscreen.dart';

class HomeNew extends StatefulWidget {
  const HomeNew({super.key});

  @override
  State<HomeNew> createState() => _HomeNewState();
}

class _HomeNewState extends State<HomeNew> {
  List<Map<String, String>> hymn_notes = [
    {
      'title': ' There’s peace in my heart ',
      'lyrics': '''
1.  There’s A Peace In My Heart That The World Never Gave,
A Peace It Can Not Take Away;
Though The Trials Of Life May Surround Like A Cloud,
I’ve A Peace That Has Come There To Stay.

Constantly Abiding, Jesus Is Mine;
Constantly Abiding, Rapture Divine;
He Never Leaves Me Lonely, Whispers, O So Kind:
‘I Will Never Leave Thee,’ Jesus Is Mine.

2.  All The World Seemed To Sing Of A Saviour And King,
When Peace Sweetly Came To My Heart;
Troubles All Fled Away And My Night Turned To Day,
Blessed Jesus, How Glorious Thou Art!

3.  This Treasure I Have In A Temple Of Clay,
While Here On His Footstool I Roam;
But He’s Coming To Take Me Some Glorious Day,
Over There To My Heavenly Home!
                        ''',
    },
    {
      'title': ' I have a song I love to sing',
      'lyrics': '''
1.  I have a song I love to sing,
  Since I have been redeemed,
Of my Redeemer, Savior, King—
  Since I have been redeemed.
 
Since I have been redeemed.
Since I have been redeemed,
I will glory in His name;
Since I have been redeemed,
I will glory in the Savior’s name.

2.  I have a Christ that satisfies,
  Since I have been redeemed,
To do His will my highest prize—
  Since I have been redeemed.

3.  I have a witness bright and clear,
  Since I have been redeemed,
Dispelling every doubt and fear—
  Since I have been redeemed.

4.  I have a joy I can’t express,
  Since I have been redeemed,
All through the Lord, my righteousness—
  Since I have been redeemed.

5.  I have a God who is for me,
  Since I have been redeemed,
With whom I’ll dwell eternally—
  Since I have been redeemed.  

                        ''',
    },
    {
      'title': ' I remember when my burdens rolled away',
      'lyrics': '''
1.  I remember when my burdens rolled away;
I had carried them for years, night and day.
When I sought the blessèd Lord,
And I took Him at His word,
Then at once all my burdens rolled away.

Refrain
Rolled away, rolled away,
I am happy since my burdens rolled away.
Rolled away, rolled away,
I am happy since my burdens rolled away.

2.  I remember when my burdens rolled away;
That I feared would never leave, night or day.
Jesus showed to me the loss,
So I left them at the cross;
I was glad when my burdens rolled away.

3.  I remember when my burdens rolled away,
That had hindered me for years, night and day.
As I sought the throne of grace,
Just a glimpse of Jesus’ face,
And I knew that my burdens could not stay.

4.  I am singing since my burdens rolled away;
There’s a song within my heart night and day.
I am living for my King,
And with joy I shout and sing:
Hallelujah, all my burdens rolled away! [Refrain]

                        ''',
    },
    {
      'title': ' Sing them over again to me',
      'lyrics': '''

1.  Sing them over again to me,
Wonderful words of life;
Let me more of their beauty see,
Wonderful words of life.
Words of life and beauty
Teach me faith and duty;

Refrain:
Beautiful words, wonderful words,
Wonderful words of life;
Beautiful words, wonderful words,
Wonderful words of life.

2.  Christ, the blessed One, gives to all
Wonderful words of life;
Sinner, list to the loving call,
Wonderful words of life.
All so freely given,
Wooing us to heaven;

3.  Sweetly echo the Gospel call,
Wonderful words of life;
Offer pardon and peace to all,
Wonderful words of life.
Jesus, only Savior,
Sanctify forever;

                        ''',
    },
    {
      'title': ' I will sing of my Redeemer',
      'lyrics': '''

1.  I will sing of my Redeemer
and his wondrous love to me;
on the cruel cross he suffered,
from the curse to set me free.
Sing, O sing of my Redeemer!
With his blood he purchased me;
on the cross he sealed my pardon,
paid the debt, and made me free.

2.  I will tell the wondrous story,
how my lost estate to save,
in his boundless love and mercy,
he the ransom freely gave.
I will praise my dear Redeemer,
his triumphant power I'll tell:
how the victory he gives me
over sin and death and hell.

3.  I will sing of my Redeemer
and his heavenly love for me;
he from death to life has brought me,
Son of God, with him to be.
Sing, O sing of my Redeemer!
With his blood he purchased me;
on the cross he sealed my pardon,
paid the debt, and made me free.

                        ''',
    },

    {
      'title': ' Earthly pleasures vainly call me',
      'lyrics': '''

1.  Earthly pleasures vainly call me,
  I would be like Jesus;
Nothing worldly shall enthrall me,
  I would be like Jesus.
 
Be like Jesus, this my song,
  In the home and in the throng;
Be like Jesus, all day long!
    I would be like Jesus.

2.  He has broken every fetter,
  I would be like Jesus;
That my soul may serve Him better,
  I would be like Jesus.

3.  All the way from earth to glory,
  I would be like Jesus;
Telling o’er and o’er the story,
  I would be like Jesus.

                        ''',
    },

    {
      'title': ' Foursquare we stand',
      'lyrics': '''
1. Foursquare we stand for the living word
For the word of God
Telling to all the story of Jesus, stem of Jesse’s rod
Man of sorrow and of grief, dying on the tree
Mighty Redeemer, glorious Savior
Jesus of Calvary

Preach the Foursquare Gospel
The Foursquare Gospel
Clear let the Foursquare message ring
(Let it ring)
Jesus only Savior, Baptizer and Healer
Jesus the coming King

2.  Unfurl your banners and forward go
Oh ye ransomed host
Trusting in Jesus Mighty Baptizer
With the Holy Ghost
Lion of Judah, King of kings, Lord of lords is He
Clothing HIs church with power to witness
Leading to victory

3.  Catch up your shield oh ye living Church
Christ of Galilee
Bore all our sickness, carried our sorrows
Set the prisoners free
Lift the fallen, help the faith, dry the weeping eyes
Come bring your sickness
to thy physician, for He is passing by.

4.  Lift your eyes, then unto the hills
Lift your voice and sing
The cloud of heavens aflame with glory
greet the coming king
Swift as wings of eagle’s flight
shall He come again

                        ''',
    },
    {
      'title': ' My heart was distressed',
      'lyrics': '''
1.  My heart was distressed ’neath Jehovah’s dread frown,
And low in the pit where my sins dragged me down;
I cried to the Lord from the deep miry clay,
Who tenderly brought me out to golden day.

Refrain:
He brought me out of the miry clay,
He set my feet on the Rock to stay;
He puts a song in my soul today,
A song of praise, hallelujah!

2.  He placed me upon the strong Rock by His side,
My steps were established and here I’ll abide;
No danger of falling while here I remain,
But stand by His grace until the crown I gain.

3.  He gave me a song, ’twas a new song of praise;
By day and by night its sweet notes I will raise;
My heart’s overflowing, I’m happy and free;
I’ll praise my Redeemer, Who has rescued me.

4.  I’ll sing of His wonderful mercy to me,
I’ll praise Him till all men His goodness shall see;
I’ll sing of salvation at home and abroad,
Till many shall hear the truth and trust in God.

5.  I’ll tell of the pit, with its gloom and despair,
I’ll praise the dear Father, who answered my prayer;
I’ll sing my new song, the glad story of love,
Then join in the chorus with the saints above.

                        ''',
    },

    {
      'title': ' In sorrow I wandered, my spirit oppres',
      'lyrics': '''
1.
In sorrow I wandered, my spirit opprest,
But now I am happy—securely I rest;
From morning till evening glad carols I raise,
And fill all my moments with singing and praise.

Chorus:
Oh, glory to Jesus, my Savior divine,
A wonderful Savior is Jesus, is mine;
From morning till evening glad carols I raise,
And fill all my moments with singing and praise.

2.
He sought me and found me, though far I had strayed,
A wonderful Savior who loved me and prayed;
He threw His strong arms of compassion around,
And tenderly lifted me up from the ground.

3.
He gave me a robe of pure whiteness to wear,
And joys that are lasting, and blessings so rare;
A crown He will give me when home I shall go,
And dwell in His presence, no more filled with woe.

                        ''',
    },
    {
      'title': ' When we walk with the Lord',
      'lyrics': '''
1. When we walk with the Lord
In the light of His Word,
What a glory He sheds on our way;
While we do His good will,
He abides with us still,
And with all who will trust and obey.

Chorus:
Trust and obey,
For there’s no other way
To be happy in Jesus,
But to trust and obey.

2. Not a shadow can rise,
Not a cloud in the skies,
But His smile quickly drives it away;
Not a doubt or a fear,
Not a sigh or a tear,
Can abide while we trust and obey.

3. Not a burden we bear,
Not a sorrow we share,
But our toil He doth richly repay;
Not a grief or a loss,
Not a frown or a cross,
But is blest if we trust and obey.

4. But we never can prove
The delights of His love,
Until all on the altar we lay;
For the favor He shows,
And the joy He bestows,
Are for them who will trust and obey.

5. Then in fellowship sweet
We will sit at His feet,
Or we’ll walk by His side in the way;
What He says we will do;
Where He sends, we will go,
Never fear, only trust and obey.
                        ''',
    },
    {
      'title': ' When all my labors and trials are o’er',
      'lyrics': '''
1. When all my labors and trials are o’er,
And I am safe on that beautiful shore,
Just to be near the dear Lord I adore,
Will through the ages be glory for me.

Chorus:
Oh, that will be glory for me,
Glory for me, glory for me,
When by His grace I shall look on His face,
That will be glory, be glory for me.

2. When, by the gift of His infinite grace,
I am accorded in heaven a place,
Just to be there and to look on His face,
Will through the ages be glory for me.

3. Friends will be there I have loved long ago;
Joy like a river around me will flow;
Yet, just a smile from my Savior, I know,
Will through the ages be glory for me.
                        ''',
    },
    {
      'title': ' Anywhere with Jesus I can safely go',
      'lyrics': '''
1. Anywhere with Jesus I can safely go,
Anywhere He leads me in this world below;
Anywhere without Him dearest joys would fade;
Anywhere with Jesus I am not afraid.

Chorus:
Anywhere! Anywhere! Fear I cannot know;
Anywhere with Jesus I can safely go.

2. Anywhere with Jesus I am not alone,
Other friends may fail me, He is still my own;
Though His hand may lead me over dreary ways,
Anywhere with Jesus is a house of praise.

3. Anywhere with Jesus I can go to sleep,
When the darkening shadows round about me creep;
Knowing I shall waken never more to roam,
Anywhere with Jesus will be home, sweet home.
                        ''',
    },
    {
      'title': ' I am Thine, O Lord, I have heard Thy voice',
      'lyrics': '''
1. I am Thine, O Lord, I have heard Thy voice,
And it told Thy love to me;
But I long to rise in the arms of faith
And be closer drawn to Thee.

Chorus:
Draw me nearer, nearer, blessed Lord,
To the cross where Thou hast died;
Draw me nearer, nearer, nearer, blessed Lord,
To Thy precious, bleeding side.

2. Consecrate me now to Thy service, Lord,
By the pow’r of grace divine;
Let my soul look up with a steadfast hope,
And my will be lost in Thine.

3. Oh, the pure delight of a single hour
That before Thy throne I spend,
When I kneel in prayer, and with Thee, my God,
I commune as friend with friend!

4. There are depths of love that I cannot know
Till I cross the narrow sea;
There are heights of joy that I may not reach
Till I rest in peace with Thee.
                        ''',
    },
    {
      'title': ' There’s a land that is fairer than day',
      'lyrics': '''
1. There’s a land that is fairer than day,
And by faith we can see it afar;
For the Father waits over the way,
To prepare us a dwelling place there.

Chorus:
In the sweet by and by,
We shall meet on that beautiful shore;
In the sweet by and by,
We shall meet on that beautiful shore.

2. We shall sing on that beautiful shore
The melodious songs of the blest;
And our spirits shall sorrow no more,
Not a sigh for the blessing of rest.

3. To our bountiful Father above,
We will offer our tribute of praise
For the glorious gift of His love,
And the blessings that hallow our days.
                        ''',
    },
    {
      'title': ' When we walk with the Lord',
      'lyrics': '''When we walk with the Lord
                        In the light of His Word,
                        What a glory He sheds on our way;
                        While we do His good will,
                        He abides with us still,
                        And with all who will trust and obey.
                        Trust and obey,
                        For there’s no other way
                        To be happy in Jesus,
                        But to trust and obey.
                        2
                        Not a shadow can rise,
                        Not a cloud in the skies,
                        But His smile quickly drives it away;
                        Not a doubt or a fear,
                        Not a sigh or a tear,
                        Can abide while we trust and obey.
                        3
                        Not a burden we bear,
                        Not a sorrow we share,
                        But our toil He doth richly repay;
                        Not a grief or a loss,
                        Not a frown or a cross,
                        But is blest if we trust and obey.
                        4
                        But we never can prove
                        The delights of His love,
                        Until all on the altar we lay;
                        For the favor He shows,
                        And the joy He bestows,
                        Are for them who will trust and obey.
                        5
                        Then in fellowship sweet
                        We will sit at His feet,
                        Or we’ll walk by His side in the way;
                        What He says we will do;
                        Where He sends, we will go,
                      'Never fear, only trust and obey.''',
    },
    {
      'title': ' God of our fathers, whose almighty hand',
      'lyrics': '''
1. God of our fathers, whose almighty hand
Leads forth in beauty all the starry band
Of shining worlds in splendor through the skies,
Our grateful songs before Thy throne arise.

2. Thy love divine hath led us in the past;
In this free land by Thee our lot is cast;
Be Thou our Ruler, Guardian, Guide, and Stay,
Thy Word our law, Thy paths our chosen way.

3. From war’s alarms, from deadly pestilence,
Be Thy strong arm our ever sure defense;
Thy true religion in our hearts increase,
Thy bounteous goodness nourish us in peace.

4. Refresh Thy people on their toilsome way,
Lead us from night to never-ending day;
Fill all our lives with love and grace divine,
And glory, laud, and praise be ever Thine.
                        ''',
    },
    {
      'title': ' Encamped along the hills of light',
      'lyrics': '''
1. Encamped along the hills of light,
Ye Christian soldiers, rise,
And press the battle ere the night
Shall veil the glowing skies.
Against the foe in vales below
Let all our strength be hurled;
Faith is the victory, we know,
That overcomes the world.

Chorus:
Faith is the victory!
Faith is the victory!
Oh, glorious victory,
That overcomes the world.

2. His banner over us is love,
Our sword the Word of God;
We tread the road the saints above
With shouts of triumph trod.
By faith, they like a whirlwind’s breath,
Swept on o’er every field;
The faith by which they conquered death
Is still our shining shield.

3. On every hand the foe we find
Drawn up in dread array;
Let tents of ease be left behind,
And onward to the fray.
Salvation’s helmet on each head,
With truth all girt about,
The earth shall tremble ’neath our tread,
And echo with our shout.

4. To him that overcomes the foe,
White raiment shall be giv’n;
Before the angels he shall know
His name confessed in heav’n.
Then onward from the hills of light,
Our hearts with love aflame,
We’ll vanquish all the hosts of night,
In Jesus’ conqu’ring name.
                        ''',
    },
    {
      'title': ' A friend of Jesus, oh, what bliss',
      'lyrics': '''
1. A friend of Jesus, oh, what bliss,
That one so vile as I
Should ever have a friend like this
To lead me to the sky!

Chorus:
Friendship with Jesus,
Fellowship divine;
Oh, what blessed, sweet communion,
Jesus is a friend of mine.

2. A friend when other friendships cease,
A friend when others fail,
A friend who gives me joy and peace,
A friend when foes assail.

3. A friend when sickness lays me low,
A friend when death draws near,
A friend as through the vale I go,
A friend to help and cheer.

4. A friend when life’s short race is o’er,
A friend when earth is past,
A friend to meet on heaven’s shore,
A friend when home at last.
                        ''',
    },
    {
      'title': 'Praise God, from whom all blessings flow',
      'lyrics': '''
1. Praise God, from whom all blessings flow;
Praise Him, all creatures here below;
Praise Him above, ye heav’nly host;
Praise Father, Son, and Holy Ghost!

2. Praise God the Father who’s the source;
Praise God the Son who is the course;
Praise God the Spirit who’s the flow;
Praise God, our portion here below!
                        ''',
    },
    {
      'title': '	My Father is rich in houses and lands	',
      'lyrics': '''
1.  My Father is rich in houses and lands,
He holdeth the wealth of the world in His hands!
Of rubies and diamonds, of silver and gold,
His coffers are full, He has riches untold.
 
I’m a child of the King,
A child of the King:
With Jesus my Savior,
I’m a child of the King.

2.  My Father’s own Son, the Savior of men,
Once wandered on earth as the poorest of them.
But now He is pleading our pardon on high,
That we may be His when He comes by and by.

3.  I once was an out-cast stranger on earth,
A sinner by choice, and an alien by birth;
But I’ve been adopted, my name’s written down,
An heir of salvation, the kingdom and crown.

4.  Though poor on this earth, oh, why should I care?
Since glorious things for me God doth prepare;
Though trials abound, yet, still I may sing:
All glory to God, I’m a child of the King.''',
    },
    {
      'title': ' When we walk with the Lord',
      'lyrics': '''
1. When we walk with the Lord
In the light of His Word,
What a glory He sheds on our way;
While we do His good will,
He abides with us still,
And with all who will trust and obey.

Trust and obey,
For there’s no other way
To be happy in Jesus,
But to trust and obey.

2. Not a shadow can rise,
Not a cloud in the skies,
But His smile quickly drives it away;
Not a doubt or a fear,
Not a sigh or a tear,
Can abide while we trust and obey.

3. Not a burden we bear,
Not a sorrow we share,
But our toil He doth richly repay;
Not a grief or a loss,
Not a frown or a cross,
But is blest if we trust and obey.

4. But we never can prove
The delights of His love,
Until all on the altar we lay;
For the favor He shows,
And the joy He bestows,
Are for them who will trust and obey.

5. Then in fellowship sweet
We will sit at His feet,
Or we’ll walk by His side in the way;
What He says we will do;
Where He sends, we will go,
Never fear, only trust and obey.
                        ''',
    },
    {
      'title': ' Joys are flowing like a river',
      'lyrics': '''
1. Joys are flowing like a river,
Since the Comforter has come;
He abides with us forever,
Makes the trusting heart His home.
Blessed quietness, holy quietness—
What assurance in my soul!
On the stormy sea He speaks peace to me.
How the billows cease to roll!

2. Bringing life and health and gladness
All around, this heavenly Guest
Banished unbelief and sadness,
Changed our weariness to rest.

3. Like the rain that falls from heaven,
Like the sunlight from the sky,
So the Holy Ghost is given,
Coming to us from on high.

4. See a fruitful field is growing
Blessed fruits of righteousness,
And the streams of life are flowing
In the lonely wilderness.

5. What a wonderful salvation
Where we always see His face!
What a perfect habitation!
What a quiet resting place!
                        ''',
    },
    {
      'title': ' Marvelous grace of our loving Lord',
      'lyrics': '''
1. Marvelous grace of our loving Lord,
Grace that exceeds our sin and our guilt!
Yonder on Calvary’s mount outpoured,
There where the blood of the Lamb was spilled.

Chorus:
Grace, grace, God’s grace,
Grace that will pardon and cleanse within;
Grace, grace, God’s grace,
Grace that is greater than all our sin!

2. Sin and despair, like the sea waves cold,
Threaten the soul with infinite loss;
Grace that is greater, yes, grace untold,
Points to the refuge, the mighty cross.

3. Dark is the stain that we cannot hide;
What can we do to wash it away?
Look! There is flowing a crimson tide,
Brighter than snow you may be today.

4. Marvelous, infinite, matchless grace,
Freely bestowed on all who believe!
You that are longing to see His face,
Will you this moment His grace receive?
                        ''',
    },
    {
      'title': ' A Wonderful Savior is Jesus my Lord',
      'lyrics': '''
1. A wonderful Savior is Jesus my Lord,
A wonderful Savior to me;
He hideth my soul in the cleft of the rock,
Where rivers of pleasure I see.

Chorus:
He hideth my soul in the cleft of the rock
That shadows a dry, thirsty land;
He hideth my life in the depths of His love,
And covers me there with His hand,
And covers me there with His hand.

2. A wonderful Savior is Jesus my Lord,
He taketh my burden away;
He holdeth me up, and I shall not be moved,
He giveth me strength as my day.

3. With numberless blessings each moment He crowns,
And filled with His fullness divine,
I sing in my rapture, oh, glory to God
For such a Redeemer as mine!

4. When clothed with His brightness transported I rise
To meet Him in clouds of the sky,
His perfect salvation, His wonderful love,
I’ll shout with the millions on high.
                        ''',
    },

    {
      'title': ' Who can cheer the heart like Jesus',
      'lyrics': '''
1. Who can cheer the heart like Jesus,
By His presence all divine?
True and tender, pure and precious,
O how blest to call Him mine!

Chorus:
All that thrills my soul is Jesus;
He is more than life to me;
And the fairest of ten thousand
In my blessed Lord I see.

2. Love of Christ so freely given,
Grace of God beyond degree,
Mercy higher than the heaven,
Deeper than the deepest sea.

3. What a wonderful redemption!
Never can a mortal know
How my sin, though red like crimson,
Can be whiter than the snow.

4. Every need His hand supplying,
Every good in Him I see;
On His strength divine relying,
He is all in all to me.

5. By the crystal-flowing river
With the ransomed I will sing,
And forever and forever
Praise and glorify the King.
                        ''',
    },

    {
      'title': ' Thou my everlasting Portion',
      'lyrics': '''
1. Thou my everlasting Portion,
More than friend or life to me,
All along my pilgrim journey,
Savior, let me walk with Thee.

Chorus:
Close to Thee, close to Thee,
Close to Thee, close to Thee;
All along my pilgrim journey,
Savior, let me walk with Thee.

2. Not for ease or worldly pleasure,
Not for fame my prayer shall be;
Gladly will I toil and suffer,
Only let me walk with Thee.

Chorus:
Close to Thee, close to Thee,
Close to Thee, close to Thee;
Gladly will I toil and suffer,
Only let me walk with Thee.

3. Lead me through the vale of shadows,
Bear me o’er life’s fitful sea;
Then the gate of life eternal
May I enter, Lord, with Thee.

Chorus:
Close to Thee, close to Thee,
Close to Thee, close to Thee;
Then the gate of life eternal
May I enter, Lord, with Thee.
                        ''',
    },
    {
      'title': ' Abide with me; fast falls the eventide',
      'lyrics': '''
Abide with me! fast falls the eventide;
The darkness deepens; Lord, with me abide!
When other helpers fail and comforts flee,
Help of the helpless, oh, abide with me.

2
Swift to its close ebbs out life’s little day;
Earth’s joys grow dim, its glories pass away;
Change and decay in all around I see;
O Thou who changest not, abide with me.

3
Come not in terrors, as the King of kings;
But kind and good, with healing in Thy wings:
Tears for all woes, a heart for every plea;
Come, Friend of sinners, thus abide with me.

4
I need Thy presence every passing hour:
What but Thy grace can foil the tempter’s power?
Who like Thyself my guide and stay can be?
Through cloud and sunshine, oh, abide with me.

5
I fear no foe, with Thee at hand to bless:
Ills have no weight, and tears no bitterness:
Where is death’s sting? where, grave, thy victory?
I triumph still, if Thou abide with me.
                        ''',
    },
    {
      'title': ' A mighty fortress is our God',
      'lyrics': '''
A mighty Fortress is our God,
A Bulwark never failing;
Our Helper He amid the flood
Of mortal ills prevailing
For still our ancient foe
Doth seek to work us woe;
His craft and power are great,
And, armed with cruel hate,
On earth is not his equal.

2
Did we in our own strength confide,
Our striving would be losing;
Were not the right Man on our side,
The Man of God’s own choosing:
Dost ask who that may be?
Christ Jesus, it is He;
Lord Sabaoth His Name,
From age to age the same,
And He must win the battle.

3
And though this world, with devils filled,
Should threaten to undo us,
We will not fear, for God hath willed
His truth to triumph through us:
The Prince of Darkness grim,
We tremble not for him;
His rage we can endure,
For lo! his doom is sure,
One little word shall fell him.

4
That Word above all earthly powers,
No thanks to them, abideth;
The Spirit and the gifts are ours
Through Him who with us sideth:
Let goods and kindred go,
This mortal life also;
The body they may kill:
God’s truth abideth still,
His Kingdom is forever.
                        ''',
    },
    {
      'title': ' Love divine, all loves excelling',
      'lyrics': '''
Love divine, all loves excelling,
Joy of Heav’n to earth come down;
Fix in us thy humble dwelling;
All thy faithful mercies crown!
Jesus, Thou art all compassion,
Pure unbounded love Thou art;
Visit us with Thy salvation,
Enter every trembling heart.

Breathe, O breathe Thy loving Spirit
Into every troubled breast!
Let us all in Thee inherit;
Let us find that second rest.
Take away our bent to sinning;
Alpha and Omega be;
End of faith, as its beginning
Set our hearts at liberty.

Come, Almighty to deliver,
Let us all Thy life receive;
Suddenly return, and never,
Nevermore Thy temples leave.
Thee we would be always blessing,
Serve Thee as Thy hosts above,
Pray and praise Thee without ceasing,
Glory in Thy perfect love.

Finish, then, Thy new creation;
Pure and spotless let us be;
Let us see Thy great salvation
Perfectly restored in Thee;
Changed from glory into glory,
Till in Heav’n we take our place,
Till we cast our crowns before Thee,
Lost in wonder, love, and praise.
                        ''',
    },
    {
      'title': ' Does Jesus care',
      'lyrics': '''
Does Jesus care when my heart is pained
Too deeply for mirth or song,
As the burdens press,
And the cares distress,
And the way grows weary and long?
O yes, He cares, I know He cares,
His heart is touched with my grief;
When the days are weary,
The long night dreary,
I know my Savior cares.
                              
                              
2
Does Jesus care when my way is dark
With a nameless dread and fear?
As the daylight fades
Into deep night shades,
Does He care enough to be near?
                              
                              
3
Does Jesus care when I’ve tried and failed
To resist some temptation strong;
When for my deep grief
There is no relief,
Though my tears flow all the night long?
                              
                              
4
Does Jesus care when I’ve said “goodbye”
To the dearest on earth to me,
And my sad heart aches
Till it nearly breaks,
Is it aught to Him? Does He see?
                        ''',
    },
    {
      'title': ' Tell me the story of Jesus',
      'lyrics': '''
1. Tell me the story of Jesus,
Write on my heart every word;
Tell me the story most precious,
Sweetest that ever was heard.
Tell how the angels in chorus,
Sang as they welcomed His birth,
“Glory to God in the highest!
Peace and good tidings to earth.”

Refrain:
Tell me the story of Jesus,
Write on my heart every word;
Tell me the story most precious,
Sweetest that ever was heard.

2. Fasting alone in the desert,
Tell of the days that are past,
How for our sins He was tempted,
Yet was triumphant at last.
Tell of the years of His labor,
Tell of the sorrow He bore;
He was despised and afflicted,
Homeless, rejected and poor.

3. Tell of the cross where they nailed Him,
Writhing in anguish and pain;
Tell of the grave where they laid Him,
Tell how He liveth again.
Love in that story so tender,
Clearer than ever I see;
Stay, let me weep while you whisper,
“Love paid the ransom for me.”

4. Tell how He’s gone back to heaven,
Up to the right hand of God:
How He is there interceding
While on this earth we must trod.
Tell of the sweet Holy Spirit
He has poured out from above;
Tell how He’s coming in glory
For all the saints of His love.
                        ''',
    },
    {
      'title': '	When my life work is ended',
      'lyrics':
          '1. When My Life-Work Is Ended, And I Cross The Swelling Tide,'
          'When The Bright And Glorious Morning I Shall See;'
          'I Shall Know My Redeemer When I Reach The Other Side,'
          'And His Smile Will Be The First To Welcome Me.\n'
          '                                          \n'
          '2. I Shall Know Him, I Shall Know Him'
          'As Redeemed By His Side I Shall Stand,'
          'I Shall Know Him, I Shall Know Him'
          'By The Print Of The Nails In His Hand.\n'
          '                                          \n'
          '3. Oh, The Soul-Thrilling Rapture When I View His Blessed Face,'
          'And The Lustre Of His Kindly Beaming Eye;'
          'How My Full Heart Will Praise Him For The Mercy, Love, And Grace'
          'That Prepares Me For A Mansion In The Sky.\n'
          '                                          \n'
          '4. Oh, The Dear Ones In Glory, How They Beckon Me To Come,'
          'And Our Parting At The River I Recall;'
          'To The Sweet Vales Of Eden They Will Sing My Welcome Home,'
          'But I Long To Meet My Saviour First Of All.\n'
          '                                          \n'
          '5. Through The Gates To The City In A Robe Of Spotless White,'
          'He Will Lead Me Where No Tears Shall Ever Fall;'
          'in The Glad Song Of Ages I Shall Mingle With Delight;'
          'But I Long To Meet My Saviour First Of All.\n',
    },
    {
      'title': ' Far away in the depths of my spirit tonight',
      'lyrics': '''
1. Far Away In The Depths Of My Spirit Tonight
Rolls A Melody Sweeter Than Psalm;
In Celestial Strains It Unceasingly Falls
O’er My Soul Like An Infinite Calm.

2. Peace, Peace, Wonderful Peace,
Coming Down From The Father Above!
Sweep Over My Spirit Forever, I Pray
In Fathomless Billows Of Love!

3. What A Treasure I Have In This Wonderful Peace,
Buried Deep In The Heart Of My Soul,
So Secure That No Power Can Mine It Away,
While The Years Of Eternity Roll!

4. Peace, Peace, Wonderful Peace,
Coming Down From The Father Above!
Sweep Over My Spirit Forever, I Pray
In Fathomless Billows Of Love!

5. I Am Resting Tonight In This Wonderful Peace,
Resting Sweetly In Jesus’ Control;
For I’m Kept From All Danger By Night And By Day,
And His Glory Is Flooding My Soul!

6. Peace, Peace, Wonderful Peace,
Coming Down From The Father Above!
Sweep Over My Spirit Forever, I Pray
In Fathomless Billows Of Love!

7. And I Think When I Rise To That City Of Peace,
Where The Anchor Of Peace I Shall See,
That One Strain Of The Song Which The Ransomed Will Sing
In That Heavenly Kingdom Will Be:

8. Peace, Peace, Wonderful Peace,
Coming Down From The Father Above!
Sweep Over My Spirit Forever, I Pray
In Fathomless Billows Of Love!

9. Ah, Soul! Are You Here Without Comfort And Rest,
Marching Down The Rough Pathway Of Time?
Make Jesus Your Friend Ere The Shadows Grow Dark;
O Accept Of This Peace So Sublime!

10. Peace, Peace, Wonderful Peace,
Coming Down From The Father Above!
Sweep Over My Spirit Forever, I Pray
In Fathomless Billows Of Love!
                        ''',
    },
    {
      'title': ' The Lord our Rock, in Him we hide',
      'lyrics': '''
The Lord’s Our Rock, In Him We Hide,
A Shelter In The Time Of Storm;
Secure Whatever Ill Betide,
A Shelter In The Time Of Storm.

Oh, Jesus Is A Rock In A Weary Land,
A Weary Land, A Weary Land;
Oh, Jesus Is A Rock In A Weary Land,
A Shelter In The Time Of Storm.

A Shade By Day, Defense By Night,
A Shelter In The Time Of Storm;
No Fears Alarm, No Foes Afright,
A Shelter In The Time Of Storm.

Oh, Jesus Is A Rock In A Weary Land,
A Weary Land, A Weary Land;
Oh, Jesus Is A Rock In A Weary Land,
A Shelter In The Time Of Storm.

The Raging Storms May Round Us Beat,
A Shelter In The Time Of Storm;
We Will Never Leave Our Safe Retreat,
A Shelter In The Time Of Storm.

Oh, Jesus Is A Rock In A Weary Land,
A Weary Land, A Weary Land;
Oh, Jesus Is A Rock In A Weary Land,
A Shelter In The Time Of Storm.

O Rock Divine, O Refuge Dear,
A Shelter In The Time Of Storm;
Be Thou Our Helper Ever Near,
A Shelter In The Time Of Storm.

Oh, Jesus Is A Rock In A Weary Land,
A Weary Land, A Weary Land;
Oh, Jesus Is A Rock In A Weary Land,
A Shelter In The Time Of Storm.
                        ''',
    },
    {
      'title': ' I stand amazed in the presence',
      'lyrics': '''
1. 
I stand amazed in the presence
Of Jesus the Nazarene,
And wonder how He could love me,
A sinner condemned, unclean.
How marvelous! How wonderful!
And my song shall ever be:
How marvelous! How wonderful!
Is my Savior’s love for me!

2
For me it was in the garden,
He prayed: “Not my will, but Thine.”
He had no tears for His own griefs,
But sweat-drops of blood for mine.

3
In pity angels beheld Him,
And came from the world of light
To strengthen Him in the sorrows
He bore for my soul that night.

4
He took my sins and my sorrows,
He made them His very own;
He bore the burden to Calv’ry,
And suffered, and died alone.

5
When with the ransomed in glory
His face I at last shall see,
’Twill be my joy through the ages
To sing of His love for me.
                        ''',
    },
    {
      'title': ' would you live for Jesus',
      'lyrics': '''
1. Would You Live For Jesus, And Be Always Pure And Good?
Would You Walk With Him Within The Narrow Road?
Would You Have Him Bear Your Burden, Carry All Your Load?
Let Him Have His Way With Thee.

2. His Power Can Make You What You Ought To Be;
His Blood Can Cleanse Your Heart And Make You Free;
His Love Can Fill Your Soul, And You Will See
‘Twas Best For Him To Have His Way With Thee.

3. Would You Have Him Make You Free, And Follow At His Call?
Would You Know The Peace That Comes By Giving All?
Would You Have Him Save You, So That You Can Never Fall?
Let Him Have His Way With Thee.

4. Would You In His Kingdom Find A Place Of Constant Rest?
Would You Prove Him True In Providential Test?
Would You In His Service Labour Always At Your Best?
Let Him Have His Way With Thee.
                        ''',
    },
    {
      'title': ' Blessed assurance, Jesus is mine',
      'lyrics': '''
1. Blessed assurance, Jesus is mine
O what a foretaste of glory divine
Heir of salvation, purchase of God
I'm born of His Spirit, washed in His blood

2. This is my story, this is my song
Praising my Savior all the day long
This is my story, this is my song
Praising my Savior all the day long

3. Perfect submission, perfect delight
Visions of rapture now burst on my sight
Angels descending, bring from above
Echoes of mercy, whispers of love

4. This is my story, this is my song
Praising my Savior all the day long
This is my story, this is my song
Praising my Savior all the day long

5. Perfect submission, all is at rest
I in my Savior, I'm happy and blest
Watching and waiting, looking above
I'm filled with God's goodness, I'm lost in His love

6. This is my story, this is my song
Praising my Savior all the day long
This is my story, this is my song
Praising my Savior all the day long
                        ''',
    },
    {
      'title': ' Haven of Rest',
      'lyrics': '''

1. My soul in sad exile was out on life’s sea,
So burdened with sin and distressed,
Till I heard a sweet voice saying, “Make Me your choice,”
And I entered the Haven of Rest.

Chorus:
I’ve anchored my soul in the Haven of Rest,
I’ll sail the wide seas no more;
The tempest may sweep o’er the wild stormy deep,
In Jesus I’m safe evermore.

2. I yielded myself to His tender embrace,
And faith taking hold of the Word,
My fetters fell off, and I anchored my soul;
The Haven of Rest is my Lord.

3. The song of my soul, since the Lord made me whole,
Has been the old story so blest
Of Jesus, who’ll save whosoever will have
A home in the Haven of Rest.

4. How precious the thought that we all may recline,
Like John, the beloved and blest,
On Jesus’ strong arm, where no tempest can harm,
Secure in the Haven of Rest.

5. O come to the Savior, He patiently waits
To save by His power divine;
Come, anchor your soul in the Haven of Rest,
And say, “My Beloved is mine.”

Chorus:
I’ve anchored my soul in the Haven of Rest,
I’ll sail the wide seas no more;
The tempest may sweep o’er the wild, stormy deep,
In Jesus I’m safe evermore.
                        ''',
    },
    {
      'title': 'Praise Him! Praise Him!',
      'lyrics': '''
1. Praise Him! Praise Him! Jesus, our blessed Redeemer!
Sing, O Earth, His wonderful love proclaim!
Hail Him! Hail Him! Highest archangels in glory;
Strength and honor give to His holy name!
Like a shepherd, Jesus will guard His children,
In His arms He carries them all day long:

Chorus:
Praise Him! Praise Him! Tell of His excellent greatness.
Praise Him! Praise Him! Ever in joyful song.

2. Praise Him! Praise Him! Jesus, our blessed Redeemer!
For our sins He suffered, and bled, and died;
He, our Rock, our hope of eternal salvation,
Hail Him! Hail Him! Jesus, the Crucified.
Sound His praises! Jesus who bore our sorrows,
Love unbounded, wonderful, deep, and strong.

Chorus:
Praise Him! Praise Him! Tell of His excellent greatness.
Praise Him! Praise Him! Ever in joyful song.

3. Praise Him! Praise Him! Jesus, our blessed Redeemer!
Heav’nly portals loud with hosannas ring!
Jesus, Savior, reigneth forever and ever;
Crown Him! Crown Him! Prophet and Priest and King!
Death is vanquished! Tell it with joy, ye faithful,
Where is now thy victory, boasting grave?
Jesus lives! No longer thy portals are cheerless;
Jesus lives, the mighty and strong to save.

Chorus:
Praise Him! Praise Him! Tell of His excellent greatness.
Praise Him! Praise Him! Ever in joyful song.
                        ''',
    },
    {
      'title': 'Preach the Word',
      'lyrics': '''
1. Preach the Word! Preach the Word!
Sound the gospel trumpet clear and strong!
Preach the Word! Preach the Word!
Let it ring throughout the world in song!
Jesus gave the call to every creature,
Teach the nations, preach His holy Word;
Tell the lost and dying of a Savior;
Spread the news till all the world has heard.

Chorus:
Preach the Word! Preach the Word!
Be a witness, true, for Christ the King;
Preach the Word! Preach the Word!
Till the world His praise shall sing!

2. Lift the cross, and let its glory guide you,
With the message of redeeming love;
Jesus saves, oh, tell it as you journey,
Till we meet in that bright land above.
                        ''',
    },
    {
      'title': ' O worship the King, all glorious above',
      'lyrics': '''
1. Oh, worship the King, all-glorious above,
Oh, gratefully sing His pow'r and His love;
Our Shield and Defender, the Ancient of Days,
Pavilioned in splendor, and girded with praise.

2. Oh, tell of His might, oh, sing of His grace,
Whose robe is the light, whose canopy space;
His chariots of wrath the deep thunderclouds form,
And dark is His path on the wings of the storm.

3. Thy bountiful care, what tongue can recite?
It breathes in the air, it shines in the light;
It streams from the hills, it descends to the plain,
And sweetly distills in the dew and the rain.

4. Frail children of dust, and feeble as frail,
In Thee do we trust, nor find Thee to fail;
Thy mercies how tender, how firm to the end,
Our Maker, Defender, Redeemer, and Friend!
                        ''',
    },
    {
      'title': 'All things bright and beautiful',
      'lyrics': '''
Refrain:
All things bright and beautiful,
all creatures great and small,
all things wise and wonderful,
the Lord God made them all.
1. Each little flow'r that opens,
each little bird that sings,
He made their glowing colors,
He made their tiny wings.
 [Refrain]

2.  The purple-headed mountain,
the river running by,
the sunset and the morning
that brightens up the sky.
 [Refrain]

3.  The cold wind in the winter,
the pleasant summer sun,
the ripe fruits in the garden:
He made them every one. 
[Refrain]

4.  He gave us eyes to see them,
and lips that we might tell
how great is God Almighty,
who has made all things well. 
[Refrain]


''',
    },
    {
      'title': ' I am Pressing on the upward way',
      'lyrics': '''
1.
I’m pressing on the upward way,
New heights I’m gaining every day;
Still praying as I onward bound,
“Lord, plant my feet on higher ground.”
 
Lord, lift me up, and let me stand
By faith on Canaan’s tableland;
A higher plane than I have found,
Lord, plant my feet on higher ground.

2.
My heart has no desire to stay
Where doubts arise and fears dismay;
Though some may dwell where these abound,
My prayer, my aim, is higher ground.

3.
I want to live above the world,
Though Satan’s darts at me are hurled;
For faith has caught the joyful sound,
The song of saints on higher ground.

4.
I want to scale the utmost height
And catch a gleam of glory bright;
But still I’ll pray till rest I’ve found,
“Lord, lead me on to higher ground.”
''',
    },
    {
      'title': ' Amazing Grace',
      'lyrics': '''
1.
Amazing grace! how sweet the sound,
That saved a wretch; like me!
I once was lost, but now am found,
Was blind, but now I see.

2.
’Twas grace that taught my heart to fear,
And grace my fears relieved;
How precious did that grace appear
The hour I first believed!

3.
The Lord hath promised good to me,
His word my hope secures;
He will my shield and portion be
As long as life endures.

4.
When we’ve been there ten thousand years,
Bright shining as the sun,
We’ve no less days to sing God’s praise
Than when we first begun.
''',
    },
    {
      'title': 'Great Is Thy Faithfulness',
      'lyrics': '''

1. Great is Thy faithfulness, O God my Father
There is no shadow of turning with Thee
Thou changest not, Thy compassions, they fail not
As Thou hast been, Thou forever will be

Great is Thy faithfulness
Great is Thy faithfulness
Morning by morning new mercies I see
All I have needed Thy hand hath provided
Great is Thy faithfulness, Lord, unto me

2. Summer and winter and springtime and harvest
Sun, moon and stars in their courses above
Join with all nature in manifold witness
To Thy great faithfulness, mercy and love

Great is Thy faithfulness
Great is Thy faithfulness
Morning by morning new mercies I see
All I have needed Thy hand hath provided
Great is Thy faithfulness, Lord, unto me

3. Pardon for sin and a peace that endureth
Thine own dear presence to cheer and to guide
Strength for today and bright hope for tomorrow
Blessings all mine with 10, 000 beside

Great is Thy faithfulness
Great is Thy faithfulness
Morning by morning new mercies I see
All I have needed Thy hand hath provided
Great is Thy faithfulness
Great is Thy faithfulness
Great is Thy faithfulness, Lord, unto me
''',
    },

    {
      'title': ' Holy holy holy',
      'lyrics': '''
1.
Holy, holy, holy
Lord God Almighty
Early in the morning, our song shall rise to Thee
Holy, holy, holy
Merciful and mighty
God in three persons, blessed Trinity

 2.
Holy, holy, holy
All the saints adore Thee
Casting down their golden crowns around the glassy sea
All the kings and rulers
Falling down before Thee
Who, wert, and art and evermore shalt be

 3.
Holy, holy, holy
Though the darkness hide Thee
Thou the eye of sinful man Thy glory may not see
Only Thou art Holy
There is none beside Thee
Perfect in power, in love and purity

4.
Holy, holy, holy
Lord God Almighty
All my words shall praise Thy name in birth and sky and sea
Holy, holy, holy
Merciful and mighty
God in three persons, blessed Trinity
Holy, holy, holy
''',
    },
    {
      'title': ' Nothing but the blood of Jesus',
      'lyrics': '''
1.
What can wash away my sin?
Nothing but the blood of Jesus
What can make me whole again?
Nothing but the blood of Jesus

[Chorus]
Oh, precious is the flow
That makes me white as snow
No other fount I know
Nothing but the blood of Jesus

2.
For my pardon this I see
Nothing but the blood of Jesus
For my cleansing this I plea
Nothing but the blood of Jesus

[Chorus]
Oh‚ precious is the flow
That makes me white as snow
No other fount I know
Nothing but the blood of Jesus

3.
Nothing can for sin atone
Nothing but the blood of Jesus
Naught of good that I have done
Nothing but the blood of Jesus
''',
    },
    {
      'title': ' O Come O ye Faithful',
      'lyrics': '''
1. O come, all ye faithful, joyful and triumphant,
O come ye, O come ye, to Bethlehem.
Come and behold Him, born the King of angels;

Refrain

O come, let us adore Him,
O come, let us adore Him,
O come, let us adore Him,
Christ the Lord.

2. True God of true God, Light from Light Eternal,
Lo, He shuns not the Virgins womb;
Son of the Father, begotten, not created;

Refrain

3. Sing, choirs of angels, sing in exultation;
O sing, all ye citizens of heaven above!
Glory to God, all glory in the highest;

Refrain

4. See how the shepherds, summoned to His cradle,
Leaving their flocks, draw nigh to gaze;
We too will thither bend our joyful footsteps;

Refrain

5. Lo! star led chieftains, Magi, Christ adoring,
Offer Him incense, gold, and myrrh;
We to the Christ Child bring our hearts oblations.

Refrain

6. Child, for us sinners poor and in the manger,
We would embrace Thee, with love and awe;
Who would not love Thee, loving us so dearly?

Refrain

7. Yea, Lord, we greet Thee, born this happy morning;
Jesus, to Thee be glory given;
Word of the Father, now in flesh appearing.

Refrain
''',
    },
    {
      'title': ' In Christ Alone',
      'lyrics': '''

1. In Christ alone my hope is found
He is my light, my strength, my song
What heights of love, what depths of peace
when fears are stilled, when strivings cease
My comforter, my all in all
Here in the love of Christ I stand
''',
    },
    {
      'title': ' What A Friend We Have In Jesus',
      'lyrics': '''
1. What a friend we have in Jesus
All our sins and griefs to bear
What a privilege to carry
Everything to God in prayer

2. O what peace we often forfeit
O what needless pain we bear
All because we do not carry
Everything to God in prayer

3. Have we trials and temptations?
Is there trouble anywhere?
We should never be discouraged
Take it to the Lord in prayer

4. Can we find a friend so faithful
Who will all our sorrows share?
Jesus knows our every weakness
Take it to the Lord in prayer
''',
    },
    {
      'title': ' Trust and Obey',
      'lyrics': '''
1. Bless the Lord oh my soul
Oh my soul
Worship His Holy name
Sing like never before
Oh my soul
I'll worship Your Holy name

2. The sun comes up
It's a new day dawning
It's time to sing Your song again
Whatever may pass
And whatever lies before me
Let me be singing
When the evening comes

3. Bless the Lord oh my soul
Oh my soul
Worship His Holy name
Sing like never before
Oh my soul
I'll worship Your Holy name

4. You're rich in love
And You're slow to anger
Your name is great
And Your heart is kind
For all Your goodness
I will keep on singing
Ten thousand reasons
For my heart to find

5. So bless the Lord oh my soul
Oh my soul
Worship His Holy name
Sing like never before
Oh my soul
I'll worship Your Holy name
Bless You Lord

6. And on that day
When my strength is failing
The end draws near
And my time has come
Still my soul will
Sing Your praise unending
Ten thousand years
And then forevermore
Forevermore

7. Bless the Lord oh my soul
Oh my soul
Worship His Holy name
Sing like never before
Oh my soul
I'll worship Your Holy name

8. Bless the Lord oh my soul
Oh my soul
Worship His Holy name
Sing like never before
Oh my soul
I'll worship Your Holy name
Yes I'll worship Your Holy name
Lord I'll worship Your Holy name

9. Sing like never before
Oh my soul
I'll worship Your Holy name
Jesus I will worship Your Holy name
Worship Your Holy name
''',
    },
  ];
  String? textcolorName;
  Color textColor = Colors.white;
  Map<String, Color> colorOptions = {
    'Red': Colors.red,
    'Green': Colors.green,
    'Blue': Colors.blue,
    'white': Colors.white,
  };

  Alignment textAlignment = Alignment.centerLeft;
  void alignmiddle() {
    setState(() {
      textAlignment = Alignment.center;
    });
  }

  void alignleft() {
    setState(() {
      textAlignment = Alignment.centerLeft;
    });
  }

  void alignright() {
    setState(() {
      textAlignment = Alignment.centerRight;
    });
  }

  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> filteredHymns = [];
  bool _searchEnabled = true;

  @override
  void initState() {
    super.initState();
    _searchEnabled = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchHymnsFromSupabase();
    });
    filteredHymns = hymn_notes;
  }

  void searchResults() {
    String text = _searchController.text;
    setState(() {
      if (text.isEmpty) {
        filteredHymns = hymn_notes;
      } else {
        filteredHymns = hymn_notes
            .where(
              (hymn) =>
                  hymn['title']!.toLowerCase().contains(text.toLowerCase()),
            )
            .toList();
      }
    });
  }

  Future<void> fetchHymnsFromSupabase() async {
    try {
      final response = await Supabase.instance.client
          .from('hymns')
          .select('title, lyrics');
      print('Fetched from Supabase:');
      print(response);
      final fetchedHymns = (response as List)
          .map<Map<String, String>>(
            (item) => {
              'title': item['title'] ?? '',
              'lyrics': item['lyrics'] ?? '',
            },
          )
          .where((item) => item['title'] != null && item['title']!.isNotEmpty)
          .toList();
      for (var hymn in fetchedHymns) {
        if (!hymn_notes.any((h) => h['title'] == hymn['title'])) {
          hymn_notes.add(hymn);
        }
      }
      setState(() {
        filteredHymns = hymn_notes;
      });
    } catch (e) {
      print('Error fetching hymns from Supabase:');
      print(e);
      ScaffoldMessenger.of(context).showSnackBar(
        snackBarAnimationStyle: AnimationStyle(
          curve: Curves.easeInOut,
          duration: Duration(seconds: 1),
        ),
        SnackBar(content: Text('check internet connection.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return SafeArea(
      child: Scaffold(
        drawer: Drawer(
          backgroundColor: Colors.black,
          child: ListView(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.black),
                child: Center(
                  child: Text(
                    'Settings',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: screenWidth * 0.07,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              ListTile(
                leading: Icon(Icons.refresh, color: Colors.white),
                title: Text(
                  'Refresh Hymns',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () async {
                  await fetchHymnsFromSupabase();
                  Navigator.pop(context);
                },
              ),
              Divider(color: Colors.white, thickness: 0.6),

              SizedBox(height: screenHeight * 0.02),

              Container(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    borderRadius: BorderRadius.circular(10),
                    hint: Text(
                      'Select Text Color',
                      style: TextStyle(color: Colors.white),
                    ),
                    value: textcolorName,
                    items: colorOptions.keys.map((String colorName) {
                      return DropdownMenuItem<String>(
                        value: colorName,
                        child: Text(colorName),
                      );
                    }).toList(),

                    onChanged: (String? newValue) {
                      setState(() {
                        textcolorName = newValue!;
                        textColor = colorOptions[textcolorName]!;
                      });
                    },
                  ),
                ),
              ),

              Divider(color: Colors.white, thickness: 0.6),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenHeight * 0.02,
                ),
                child: Text(
                  'Alignment',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: screenWidth * 0.04,
                  ),
                ),
              ),

              ListTile(
                leading: Icon(
                  Icons.align_horizontal_center,
                  color: Colors.grey,
                ),
                title: Text('center'),
                onTap: () {
                  alignmiddle();
                },
              ),
              ListTile(
                leading: Icon(Icons.align_horizontal_left, color: Colors.grey),
                title: Text('left'),
                onTap: () {
                  alignleft();
                },
              ),
              ListTile(
                leading: Icon(Icons.align_horizontal_right, color: Colors.grey),
                title: Text('right'),
                onTap: () {
                  alignright();
                },
              ),
              Divider(color: Colors.white, thickness: 0.6),
              ListTile(
                leading: Icon(Icons.info, color: Colors.white),
                title: Text('About', style: TextStyle(color: Colors.white)),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'FsfHymn',

                    applicationVersion: '1.0.0',
                    applicationIcon: Image.asset(
                      'assets/iconlogo.png',
                      width: screenWidth * 0.1,
                      height: screenHeight * 0.1,
                    ),
                    children: [
                      Text(
                        'This app allows you to view and search hymns.',
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Text(
                        'Developed by: favstudios',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: TextField(
            controller: _searchController,
            enabled: true,
            readOnly: !_searchEnabled,

            decoration: const InputDecoration(
              labelText: 'Search',
              labelStyle: TextStyle(color: Colors.white),
              border: InputBorder.none,
            ),
            style: const TextStyle(color: Colors.white),
            onChanged: (value) {
              searchResults();
            },
            onTap: () {
              if (!_searchEnabled) {
                setState(() {
                  _searchEnabled = true;
                });
              }
            },
          ),
          actions: [
            IconButton(
              onPressed: () {
                _searchController.clear();
                searchResults();
              },
              icon: const Icon(Icons.clear),
            ),
          ],
          flexibleSpace: Image.asset(
            'assets/173387.jpg',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
          toolbarHeight: 40,
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () {
            FocusScope.of(context).unfocus();
            if (_searchEnabled) {
              setState(() {
                _searchEnabled = false;
              });
            }
          },
          child: Builder(
            builder: (context) {
              if (filteredHymns.isEmpty) {
                return Center(
                  child: const Text(
                    'No hymns found.',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                );
              }
              return Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(height: screenHeight * 0.02),

                        Text(
                          'Hymn Titles',
                          style: TextStyle(
                            fontSize: screenWidth * 0.05,
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        const Divider(color: Colors.white, thickness: 1.0),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () async {
                              await fetchHymnsFromSupabase();
                            },
                            child: ListView.separated(
                              itemCount: filteredHymns.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(
                                    color: Colors.white,
                                    thickness: 1.0,
                                  ),
                              itemBuilder: (context, index) {
                                final hymn = filteredHymns[index];
                                return ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => hymnscreen(
                                          title: hymn['title']!,
                                          lyrics: hymn['lyrics']!,
                                          textcolorName: textColor,
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: textColor,
                                    backgroundColor: Colors.black,
                                  ),
                                  child: Align(
                                    alignment: textAlignment,
                                    child: Text(
                                      hymn['title']!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
