import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_9/Home%20screen/create_poll_screen.dart';
import 'package:flutter_application_9/edit_poll_screen.dart';
import 'package:flutter_application_9/sigin_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:page_transition/page_transition.dart';

class HomeShowPollScreen extends StatefulWidget {

  const HomeShowPollScreen({super.key});

  @override
  State<HomeShowPollScreen> createState() => _HomeShowPollScreenState();
}

class _HomeShowPollScreenState extends State<HomeShowPollScreen> {
  final String _currentUserId =FirebaseAuth.instance.currentUser!.uid;
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, 
      child: Scaffold(
        appBar: AppBar(
          title: Text('Create Poll',style: TextStyle(color:Colors.black)),
          centerTitle: true,
          automaticallyImplyLeading: false,
          leading: IconButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              //if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const SiginScreen()),
                  (route) => false,
                );
              //}
            },
            icon: const Icon(Icons.logout, color: Colors.red),
          ),
          actions: [IconButton(onPressed: (){}, icon: Icon(Icons.settings))],
          bottom: const TabBar(
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: Colors.orange,
            unselectedLabelColor: Colors.black,
            labelStyle: TextStyle(
              color: Colors.orange,
              fontSize: 18,
              fontWeight: FontWeight.w600,

            ),
            tabs:[
            Tab(text: 'All',),
            Tab(text:'Posted'),
            Tab(text:'Voted'),
            ]),
          ),
          body:TabBarView(
           children: [
            _buildAllPolls(),
            _buildPostedPolls(),
            Container(child:Text('All voted')),
           ],
            ),
            floatingActionButton: FloatingActionButton(onPressed: (){
              Navigator.push(context, PageTransition(type: PageTransitionType.fade,
              child: CreatePollScreen(currentUserId:_currentUserId)));
            },child: Icon(Icons.add),),
          ),
        );
        
      
      
  }
  
    Widget _buildPostedPolls(){
  return StreamBuilder<QuerySnapshot>(stream:
  FirebaseFirestore.instance.collection('Polls').where('createrId',isEqualTo: _currentUserId).snapshots(),
   builder: (context,snapshot){
    if(!snapshot.hasData){
      return Center(
        child: CircularProgressIndicator(color:Colors.orange),
      );
    }
    final polls=snapshot.data!.docs;
    return polls.isEmpty?Center(
      child: Text('No posted available',style:TextStyle(color:Colors.orange,fontSize: 20,fontWeight: FontWeight.w500)),
    ):ListView.builder(
      itemCount: polls.length,
      itemBuilder: (context,Index){
        final poll=polls[Index];
        return _buildPollCard(poll,showUserVote: false);

      });

   });
  }
  
  Widget _buildAllPolls() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('Polls')
          .where('createrId', isNotEqualTo: _currentUserId)
          .orderBy('createrId')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.orange),
          );
        }

        final polls = snapshot.data!.docs;
        if (polls.isEmpty) {
          return const Center(
            child: Text('No poll available',
                style: TextStyle(
                    color: Colors.orange,
                    fontSize: 20,
                    fontWeight: FontWeight.w500)),
          );
        }

        
        return FutureBuilder<Position>(
          future: Geolocator.getCurrentPosition(), 
          builder: (context, locationSnapshot) {
            
            if (!locationSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator(color: Colors.orange));
            }

            
            Position userPos = locationSnapshot.data!;

            return ListView.builder(
              itemCount: polls.length,
              itemBuilder: (context, index) {
                final poll = polls[index];
                final pollData = poll.data() as Map<String, dynamic>;

                
                if (pollData['lat'] != null && pollData['long'] != null) {
                  
                  double distanceInMeters = Geolocator.distanceBetween(
                    userPos.latitude,
                    userPos.longitude,
                    pollData['lat'],
                    pollData['long'],
                  );

                  
                  if (distanceInMeters > 10000) {
                    return const SizedBox.shrink(); 
                  }
                }

                
                return _buildPollCard(poll, showUserVote: true);
              },
            );
          },
        );
      },
    );
  }
  

  Widget _buildPollCard(DocumentSnapshot poll,{bool showUserVote=false}){
    final data=poll.data() as Map<String,dynamic>;
    final options=data['options'] as List<dynamic>;
    return Padding(padding: EdgeInsets.symmetric(horizontal: 20,vertical: 10),
    child: Container(
      decoration: BoxDecoration(
        color:Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color:Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
            offset: Offset(0, 5),

          )
        ]
      ),
      child:Padding(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    data['title'],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color:Colors.black87,
                    ),
                  )
                )
              ],
            ),
            const Divider(
             color:Colors.orangeAccent,
             thickness: 1,
             height: 20,

            ),
            SizedBox(height: 10,),
            for(var i=0;i<options.length;i++)...[
              Container(
                margin: EdgeInsets.symmetric(),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color:Colors.grey.withOpacity(0.2)),
                  boxShadow: [
                    BoxShadow(
                      color:Colors.grey.withOpacity(0.2),
                      blurRadius: 6,
                      spreadRadius: 1,
                      offset: Offset(0, 3),

                    )
                  ]
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                 ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child:Image.network(options[i]['imageUrl'],height: 50,width:50,fit:BoxFit.cover,
                  errorBuilder: (context,error,StackTrace){
                    return Icon(
                      Icons.image_not_supported,size:50,color:Colors.grey
                    );
                  },)
                 ),
                 SizedBox(width: 15,),
                 Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(options[i]['name'],
                    style: TextStyle(fontSize: 16,fontWeight: FontWeight.w500,color:Colors.black87),),
                    SizedBox(height: 8,),
                    LinearProgressIndicator(
                      value: (options[i]['votes'] ?? 0.0)/10,
                      color:Colors.orange,
                      backgroundColor: Colors.grey[300],

                    ),
                    if(showUserVote&&options[i]['voters']!=null&&(options[i]['voters'] as List).contains(_currentUserId))
                    Padding(padding: EdgeInsets.only(top:4),
                    child:Text('you voted',style: TextStyle(fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color:Colors.orange),))
                  ],
                 ),),
                 const SizedBox(width: 15,),
                 if(showUserVote)
                 ElevatedButton(onPressed: (){
                  handleVotes(poll.id, i, context, _currentUserId);
                 },
                 style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),

                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16,vertical: 10),
                 ),
                  child: Text('Vote',
                 style:TextStyle(
                  fontSize: 14,
                  color:Colors.white,
                 )))
                ],),
              ),
              
            ],
            SizedBox(height: 5,),
            if(!showUserVote)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(onPressed: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>EditPollScreen(poll: poll)));
                },
                icon: Icon(Icons.edit,color: Colors.orange,),
                 label: Text('Edit',style: TextStyle(color: Colors.orange),)),
                 SizedBox(width: 5,),
                 TextButton.icon(onPressed: (){
                  deletePoll(poll.id, context);
                 }, 
                 icon: Icon(Icons.delete,color:Colors.red),
                 label:Text('delete',style: TextStyle(color:Colors.red),))
              ],
            )
          ],
        ),
      )
    ),);

  }
  Future<void> deletePoll(String pollId,BuildContext context) async {
    try {
      DocumentSnapshot pollDoc=await FirebaseFirestore.instance.collection('Polls').doc(pollId).get();
      if(pollDoc.exists){
        List<dynamic> options=pollDoc['options']??[];
        for(var option in options){
          if(option['imageUrl']!=null){
            String imageUrl = option['imageUrl'];
            String? filepath=Uri.decodeFull(Uri.parse(imageUrl).pathSegments.lastWhere((Element)=>Element.contains('poll'),
            orElse: ()=>''));
            if( filepath.isNotEmpty){
              await FirebaseStorage.instance.ref(filepath).delete();
            }
          }
        }
        await FirebaseFirestore.instance.collection('Polls').doc(pollId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('polls and associated images deleted sccussfully!')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('error deleting polls $e')));
    }
  }
  Future<void>handleVotes(String pollId,int optionIndex,BuildContext context,String currentUserId)async{
    try {
      final pollDoc=FirebaseFirestore.instance.collection('Polls').doc(pollId);
      final pollSnapShot=await pollDoc.get();
      if(pollSnapShot.exists){
        final data=pollSnapShot.data() as Map<String,dynamic>;
        final totalVotes=data['total_votes']??0;
        final options=data['options'] as List<dynamic>;

        for(var option in options){
          if(option['voters']!=null && (option['voters'] as List).contains(currentUserId)){
             ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You have already voted')));
          return ;
          }
          
        }
        final voters=options[optionIndex]['voters']??[];
        voters.add(currentUserId);
        options[optionIndex]['voters']=voters;

        options[optionIndex]['votes']=(options[optionIndex]['votes']??0)+1;
        await pollDoc.update({'options':options});
        await pollDoc.update({'total_votes':totalVotes+1});
         ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Vote submitted successfully!')));
      }
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit votes $e')));
    }

  }
}