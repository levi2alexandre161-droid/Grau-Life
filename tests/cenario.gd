extends SceneTree
func _initialize(): call_deferred('run')
func contar_visiveis(c: Node) -> int:
 var n=0
 for lote in c.lotes:
  if lote.visible: n+=1
 return n
func contar_tipo(c: Node, tipo: String) -> int:
 var total=0
 for lote in c.lotes:
  if lote.name.begins_with(tipo+'_'): total+=lote.multimesh.instance_count
 return total
func run():
 var s=load('res://estrada/rodovia.tscn').instantiate()
 root.add_child(s)
 await process_frame
 await process_frame
 var c=s.get_node('CenarioEstrada')
 var minimapa=s.get_node('MapaHUD/Minimapa')
 assert(minimapa.caminhao==s.truck and minimapa.entrega==s.destino and s.roads.size()==27)
 var pista=s.get_node('Estradas/Trecho02')
 var borda=pista.get_node('Borda0')
 assert(c.lotes.size()>0 and c.elementos_originais.size()>0)
 assert(not borda.visible and pista.get_node('Piso').visible)
 var categorias={}
 for lote in c.lotes:
  assert(lote.multimesh.instance_count>0 and lote.visibility_range_end>=c.distancia_visao)
  categorias[lote.name.get_slice('_',0)]=true
 for nome in ['central','lateral','acostamento','poste','luminaria','tronco','copa','arbusto']:
  assert(categorias.has(nome))
 for setor in c.elementos_por_setor.values():
  for tipo in ['poste','tronco','arbusto']:
   if not setor.has(tipo): continue
   for xf in setor[tipo]:
    var ponto=c.to_global(xf.origin)
    for estrutura in c.estruturas:
     var delta=estrutura.global_position-ponto
     assert(Vector2(delta.x,delta.z).length()>=c.distancia_estruturas-0.01)
 assert(contar_visiveis(c)>0 and contar_visiveis(c)<c.lotes.size())
 s.truck.global_position=Vector3(10000,0,10000)
 c._atualizar_descarte()
 assert(contar_visiveis(c)==0)
 s.truck.position=Vector3(3,0,0)
 c.ativo=false
 assert(borda.visible and contar_visiveis(c)==0)
 c.ativo=true
 assert(not borda.visible and contar_visiveis(c)>0)
 c.visible=false
 assert(borda.visible and contar_visiveis(c)==0)
 c.visible=true
 assert(not borda.visible)
 var original_count=c.elementos_originais.size()
 var numero_arvores=contar_tipo(c,'tronco')
 c.espacamento_arvores=80.0
 c.reconstruir()
 assert(c.elementos_originais.size()==original_count and not borda.visible)
 assert(contar_tipo(c,'tronco')<numero_arvores)
 assert(s.get_node('Ceu').environment.fog_mode==Environment.FOG_MODE_EXPONENTIAL)
 assert(s.destino.position.z==-540 and s.rotas.indice_rota==0)
 c.queue_free()
 await process_frame
 await process_frame
 assert(borda.visible)
 print('PASS lotes, descarte, faixas, rota e restauração')
 s.queue_free()
 await process_frame
 var girada=load('res://estrada/rodovia.tscn').instantiate()
 girada.transform=Transform3D(Basis(Vector3.UP, PI/2),Vector3(60,0,40))
 root.add_child(girada)
 await process_frame
 await process_frame
 var gerador=girada.get_node('CenarioEstrada')
 var encontrou_faixa=false
 for setor in gerador.elementos_por_setor.values():
  if setor.has('central') and not setor.central.is_empty():
   var ponto=gerador.to_global(setor.central[0].origin)
   assert(girada.on_road())
   assert(not load('res://scripts/road_segment_helper.gd').superficie(ponto,girada.roads).is_empty())
   encontrou_faixa=true
   break
 assert(encontrou_faixa)
 print('PASS cenário com cena rotacionada')
 girada.queue_free()
 await process_frame
 quit()
