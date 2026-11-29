const firstNames = ['Álvaro','Pablo','Hugo','Daniel','Mateo','Mario','Adrián','Manuel','Lucas','Alejandro','Sergio','Izan','Nicolás','Javier','Marcos','David','Antonio','Leo','Rafael','Gonzalo'];
const lastNames = ['García','Fernández','Ruiz','Navarro','López','Martín','Sánchez','Moreno','Romero','Torres','Castro','Molina','Ortega','Vega','Cruz','Herrera','Reyes','Serrano','Cano','Delgado'];
const pick = list => list[Math.floor(Math.random() * list.length)];
const id = () => crypto.randomUUID?.() ?? `${Date.now()}-${Math.random()}`;
const positions = ['POR','DEF','DEF','DEF','DEF','MED','MED','MED','MED','DEL','DEL'];
let clubDatabase = null;
export function configureClubDatabase(database) { clubDatabase = database; }
function findOfficialGroup(club) {
  const province = clubDatabase?.provinces?.find(item=>item.name===club.province);
  const category = province?.ageCategories?.find(item=>item.name===club.ageCategory);
  const level = category?.levels?.find(item=>item.name===(club.levelCategory??club.division));
  const group = level?.groups?.find(item=>item.name===club.group);
  return (group?.teams??[]).map(team=>({...team,province:club.province,ageCategory:club.ageCategory,levelCategory:level.name,division:club.division,group:group.name}));
}
function makeLeague(club, previous=[]) {
  const officialTeams=findOfficialGroup(club);
  const officialSelected=officialTeams.find(team=>team.id===club.id);
  const selected=officialSelected??club;
  const rivals=officialTeams.filter(team=>team.id!==selected.id);
  const leagueTeams=officialTeams.length?[selected,...rivals.slice(0,13)]:[club];
  const [ratingMin,ratingMax]=teamRatingRange(club);
  return leagueTeams.map((source,index)=>{
    const name=source.name, prior=previous.find(t=>t.name===name), lastSeasonPoints=prior?.points??prior?.lastSeasonPoints??Math.round(18+Math.random()*24);
    const progressed=prior?Math.max(ratingMin,Math.min(ratingMax,prior.rating+((lastSeasonPoints-21)*.12))):Math.max(ratingMin,Math.min(ratingMax,(ratingMin+ratingMax)/2+(lastSeasonPoints-21)*.12+Math.round(Math.random()*6)-3));
    return {id:source.id??`team-${index}`,name,province:club.province,division:club.division,rating:Math.round(progressed),played:0,w:0,d:0,l:0,gf:0,ga:0,points:0,form:[],lastSeasonPoints};
  });
}
export function migrateLeague(club, previous=[]) {
  const fresh=makeLeague(club,previous);
  return fresh.map(team=>{
    const old=previous.find(candidate=>candidate.id===team.id||candidate.name===team.name);
    return old?{...team,played:old.played??0,w:old.w??0,d:old.d??0,l:old.l??0,gf:old.gf??0,ga:old.ga??0,points:old.points??0,form:old.form??[],lastSeasonPoints:old.lastSeasonPoints??old.points??team.lastSeasonPoints}:team;
  });
}
function roundFixtures(clubs, week) {
  const rotation=[...clubs];
  if(rotation.length%2)rotation.push(null);
  const rounds=Math.max(1,rotation.length-1), round=(week-1)%rounds;
  for(let i=0;i<round;i++) rotation.splice(1,0,rotation.pop());
  const pairs=[];
  for(let i=0;i<rotation.length/2;i++){
    const home=rotation[i],away=rotation[rotation.length-1-i];
    if(home&&away)pairs.push([home,away]);
  }
  return week>rounds?pairs.map(([a,b])=>[b,a]):pairs;
}
export function getNextOpponent(clubs,week,teamId) {
  const fixture=roundFixtures(clubs,week).find(pair=>pair.some(team=>team.id===teamId));
  return fixture?.find(team=>team.id!==teamId);
}
function applyResult(home,away,homeGoals,awayGoals) {
  home.played++;away.played++;home.gf+=homeGoals;home.ga+=awayGoals;away.gf+=awayGoals;away.ga+=homeGoals;
  const result=homeGoals>awayGoals?1:homeGoals<awayGoals?-1:0;
  if(result>0){home.w++;home.points+=3;away.l++;}else if(result<0){away.w++;away.points+=3;home.l++;}else{home.d++;away.d++;home.points++;away.points++;}
  home.form=[...(home.form??[]),result].slice(-5);away.form=[...(away.form??[]),-result].slice(-5);
}
export const AGE_CATEGORIES = [
  { id:'prebenjamin', name:'Prebenjamín', min:6, max:7, format:'Fútbol 7' },
  { id:'benjamin', name:'Benjamín', min:8, max:9, format:'Fútbol 7' },
  { id:'alevin', name:'Alevín', min:10, max:11, format:'Fútbol 7' },
  { id:'infantil', name:'Infantil', min:12, max:13, format:'Fútbol 11' },
  { id:'cadete', name:'Cadete', min:14, max:15, format:'Fútbol 11' },
  { id:'juvenil', name:'Juvenil', min:16, max:19, format:'Fútbol 11' },
  { id:'senior', name:'Sénior', min:20, max:99, format:'Fútbol 11' }
];
export const DIVISIONS = ['Quinta Andaluza','Cuarta Andaluza','Tercera Andaluza','Segunda Andaluza','Primera Andaluza','División de Honor'];
export function ageCategory(age) { return AGE_CATEGORIES.find(c=>age>=c.min&&age<=c.max)?.name ?? 'Sin categoría'; }
export function teamRatingRange(team) {
  const level=team.levelCategory??team.division??'';
  const number=Number(level.match(/[1-5]/)?.[0]??5);
  if(level.includes('Federación'))return number===1?[95,99]:number===2?[92,98]:[90,96];
  if(level==='División de Honor')return [86,95];
  if(level==='Liga Nacional')return [84,94];
  const base=40+(5-number)*10;
  return [base,base+10];
}
function ageRangeFor(team) {
  const category=AGE_CATEGORIES.find(item=>item.name===team.ageCategory)??AGE_CATEGORIES.at(-1);
  return category.name==='Sénior'?{min:20,max:34,starters:11}:{min:category.min,max:category.max,starters:category.format==='Fútbol 7'?7:11};
}
export function starterCountForTeam(team) { return ageRangeFor(team).starters; }
export function transferFee(ovr) { return Math.max(80,Math.round((ovr*ovr)/10)); }
export function generateSquadForTeam(team,size=18) {
  const [minRating,maxRating]=teamRatingRange(team),ages=ageRangeFor(team),roster=[];
  for(let i=0;i<size;i++)roster.push({id:id(),name:`${pick(firstNames)} ${pick(lastNames)}`,pos:positions[i%positions.length],ovr:minRating+Math.floor(Math.random()*(maxRating-minRating+1)),age:ages.min+Math.floor(Math.random()*(ages.max-ages.min+1)),fitness:88+Math.floor(Math.random()*13),morale:68+Math.floor(Math.random()*24),starter:i<ages.starters,number:i+1});
  return roster;
}
export function generateRecommendedPlayers(team,count=4) {
  const players=generateSquadForTeam(team,count);
  return players.map((player,index)=>({...player,pos:['POR','DEF','MED','DEL'][index%4],starter:false,number:0,recommended:true}));
}
export function promotionOutcome(division, position, teamCount) {
  const rank=position+1;
  if(division==='Quinta Andaluza'&&rank===1)return 'ascenso';
  if(division==='Cuarta Andaluza'){if(position===teamCount-1)return 'descenso';if(rank===1)return 'ascenso';}
  if(division==='Tercera Andaluza'){if(rank<=2)return 'ascenso';if(position>=teamCount-4)return 'descenso';}
  if(division==='Segunda Andaluza'){if(rank===1)return 'ascenso';if(position>=teamCount-4)return 'descenso';}
  if(division==='Primera Andaluza'){if(rank===1)return 'ascenso';if(position>=teamCount-4)return 'descenso';}
  return 'permanece';
}
export function adjacentDivision(division, outcome) {
  const index=DIVISIONS.indexOf(division);
  if(outcome==='ascenso'&&index>=0&&index<DIVISIONS.length-1)return DIVISIONS[index+1];
  if(outcome==='descenso'&&index>0)return DIVISIONS[index-1];
  return division;
}

export function createGame(club) {
  const players=generateSquadForTeam(club);
  const clubs=makeLeague(club);
  const rivalSquads=Object.fromEntries(clubs.filter(team=>team.id!==club.id).map(team=>[team.id,generateSquadForTeam({...club,...team})]));
  const transferRecommendations=generateRecommendedPlayers(club,4);
  const roundCount=clubs.length%2===0?clubs.length-1:clubs.length;
  return { club:{...club}, players, rivalSquads, transferRecommendations, marketClubId:null, marketSearch:'', budget:club.budget??1200, morale:78, season:2026, week:1, maxWeeks:Math.max(1,roundCount)*2, formation:starterCountForTeam(club)===7?'2-3-1':'4-3-3', mentality:'Equilibrada', passing:'En corto', pressing:'Media', selectedCategory:club.ageCategory??'Sénior',positionFilter:'Todos', clubs, playerTeamId:clubs[0].id, history:[], lastMatch:null, inbox:[], screen:'tactics' };
}

export function effectiveRating(p, position) {
  const posFactor = p.pos === position ? 1 : (p.pos === 'MED' && position === 'DEF' ? .88 : .7);
  return p.ovr * posFactor * (.55 + p.fitness/200) * (.65 + p.morale/200);
}

export function simulate(state) {
  if (state.week > state.maxWeeks) return { ...state, lastMatch:{seasonEnd:true}, screen:'matchday' };
  const lineup = state.players.filter(p=>p.starter).slice(0,11);
  const lineupRating = lineup.length ? lineup.reduce((sum,p)=>sum+effectiveRating(p,p.pos),0)/lineup.length : 45;
  const poisson = lambda => { let l=Math.exp(-lambda), k=0, p=1; do {k++;p*=Math.random();} while(p>l); return k-1; };
  const momentum=team=>(team.form??[]).slice(-3).reduce((sum,result)=>sum+result,0)*.8;
  const clubs=state.clubs.map(t=>({...t}));
  let playedMatch=null;
  for(const [home,away] of roundFixtures(clubs,state.week)){
    const isUserHome=home.id===state.playerTeamId,isUserAway=away.id===state.playerTeamId;
    const playerBoost=(isUserHome||isUserAway)?(lineupRating-60)*.7+(state.mentality==='Ofensiva'?2.5:state.mentality==='Defensiva'?-1.5:0)+(state.pressing==='Alta'?-1:0):0;
    const homeRating=(home.rating??60)+momentum(home)+(isUserHome?playerBoost:0);
    const awayRating=(away.rating??60)+momentum(away)+(isUserAway?playerBoost:0);
    const edge=Math.max(-.7,Math.min(.7,(homeRating-awayRating)/25));
    const homeGoals=poisson(Math.max(.25,1.12+edge+.13));
    const awayGoals=poisson(Math.max(.25,1.12-edge));
    applyResult(home,away,homeGoals,awayGoals);
    if(isUserHome||isUserAway){
      const gf=isUserHome?homeGoals:awayGoals,ga=isUserHome?awayGoals:homeGoals;
      playedMatch={home:home.name,away:away.name,gf,ga,opponent:isUserHome?away.name:home.name,scorers:[],date:`Jornada ${state.week}`,cards:state.week>7&&Math.random()<.32?1:0};
    }
  }
  const match=playedMatch??{home:state.club.name,away:'Rival',opponent:'Rival',gf:0,ga:0,scorers:[],date:`Jornada ${state.week}`,cards:0};
  const {gf,ga}=match;
  const scorers=[];
  for(let n=0;n<gf;n++){const scorer=pick(lineup.filter(p=>p.pos==='DEL'||p.pos==='MED'));if(scorer)scorers.push(scorer.name);}
  let updatedPlayers=state.players.map(p=>({...p,fitness:Math.max(35,p.fitness-(p.starter?18:7)+Math.floor(Math.random()*6)),morale:Math.max(35,Math.min(99,p.morale+(gf>ga?3:gf<ga?-3:1)))}));
  let budget=state.budget, transferSale=null, inbox=[...(state.inbox??[])];
  const minimumSquad=ageRangeFor(state.club).starters;
  if(updatedPlayers.length>minimumSquad&&Math.random()<.12){
    const prospectPool=[...updatedPlayers].sort((a,b)=>b.ovr-a.ovr).slice(0,Math.min(4,updatedPlayers.length));
    const player=pick(prospectPool), buyer=pick(clubs.filter(team=>team.id!==state.playerTeamId));
    if(buyer){const fee=transferFee(player.ovr);updatedPlayers=updatedPlayers.filter(candidate=>candidate.id!==player.id);if(player.starter){const replacement=updatedPlayers.filter(candidate=>!candidate.starter).sort((a,b)=>b.ovr-a.ovr)[0];if(replacement)replacement.starter=true;}budget+=fee;transferSale={player:player.name,buyer:buyer.name,fee};inbox.unshift(`${buyer.name} ficha a ${player.name} por ${moneyLabel(fee)}.`);}
  }
  const result={...match,scorers,transferSale};
  const next={...state,players:updatedPlayers,clubs,budget,inbox:inbox.slice(0,10),week:state.week+1,morale:Math.max(30,Math.min(99,state.morale+(gf>ga?3:gf<ga?-4:1))),lastMatch:result,history:[result,...state.history],screen:'matchday'};
  if(next.week>next.maxWeeks) next.lastMatch={...result,seasonEnd:true};
  return next;
}

function moneyLabel(amount) { return new Intl.NumberFormat('es-ES',{style:'currency',currency:'EUR',maximumFractionDigits:0}).format(amount); }

export function promoteSeason(state) {
  const retainedAgeRange=ageRangeFor(state.club);
  let players=state.players.map(p=>({...p,age:state.club.ageCategory==='Sénior'?p.age+1:Math.min(retainedAgeRange.max,p.age+1),fitness:100,morale:Math.min(90,p.morale+5)})).filter(p=>state.club.ageCategory!=='Sénior'||p.age<39);
  const sorted=[...state.clubs].sort((a,b)=>b.points-a.points || (b.gf-b.ga)-(a.gf-a.ga));
  const userRank=sorted.findIndex(t=>t.id===state.playerTeamId);
  let outcome=promotionOutcome(state.club.division,userRank,sorted.length);
  let promotedDivision=adjacentDivision(state.club.division,outcome);
  const levelForDivision={'Quinta Andaluza':'5ª Andaluza','Cuarta Andaluza':'4ª Andaluza','Tercera Andaluza':'3ª Andaluza','Segunda Andaluza':'2ª Andaluza','Primera Andaluza':'1ª Andaluza','División de Honor':'División de Honor'};
  let nextLevelCategory=levelForDivision[promotedDivision]??state.club.levelCategory;
  let targetProvince=clubDatabase?.provinces?.find(item=>item.name===state.club.province),targetAge=targetProvince?.ageCategories?.find(item=>item.name===state.club.ageCategory),targetLevel=targetAge?.levels?.find(item=>item.name===nextLevelCategory);
  if(!targetLevel){outcome='permanece';promotedDivision=state.club.division;nextLevelCategory=state.club.levelCategory;targetLevel=targetAge?.levels?.find(item=>item.name===nextLevelCategory);}
  let club={...state.club,division:promotedDivision,levelCategory:nextLevelCategory};
  targetProvince=clubDatabase?.provinces?.find(item=>item.name===club.province);targetAge=targetProvince?.ageCategories?.find(item=>item.name===club.ageCategory);targetLevel=targetAge?.levels?.find(item=>item.name===club.levelCategory);
  if(targetLevel){const oldNumber=Number(state.club.group?.match(/\d+/)?.[0]??1),newGroup=targetLevel.groups.find(item=>item.name===`Grupo ${oldNumber}`)??targetLevel.groups[0];club={...club,group:newGroup.name};}
  const [newMin,newMax]=teamRatingRange(club);
  players=players.map(p=>({...p,ovr:Math.max(newMin,Math.min(newMax,p.ovr+(p.age<22?Math.floor(Math.random()*3):p.age>30?-1:0)))}));
  const startersNeeded=ageRangeFor(club).starters;
  while(players.filter(player=>player.starter).length<startersNeeded){const replacement=generateSquadForTeam(club,1)[0];replacement.starter=true;replacement.number=players.length+1;players.push(replacement);}
  while(players.length<18){const replacement=generateSquadForTeam(club,1)[0];replacement.starter=false;replacement.number=players.length+1;players.push(replacement);}
  const clubs=makeLeague(club,state.clubs);
  const roundCount=clubs.length%2===0?clubs.length-1:clubs.length;
  const notices=[`${sorted[0].name} se proclama campeón.`];
  if(outcome==='ascenso')notices.push(`¡Ascenso! ${club.name} competirá en ${promotedDivision}.`);
  else if(outcome==='descenso')notices.push(`${club.name} desciende a ${promotedDivision}.`);
  else notices.push(`${club.name} mantiene la categoría en ${promotedDivision}.`);
  const rivalSquads=Object.fromEntries(clubs.filter(team=>team.id!==club.id).map(team=>[team.id,generateSquadForTeam({...club,...team})]));
  return {...state,club,players,rivalSquads,transferRecommendations:generateRecommendedPlayers(club,4),marketClubId:null,marketSearch:'',budget:state.budget+Math.round((state.club.budget??1200)*.8),season:state.season+1,week:1,maxWeeks:Math.max(1,roundCount)*2,clubs,history:[],lastMatch:null,morale:78,inbox:notices,selectedCategory:club.ageCategory??'Sénior',screen:'standings'};
}
