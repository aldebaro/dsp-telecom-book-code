#fonte, usrp e modulador
from gnuradio import gr, usrp, blks2
class my_message_source(gr.top_block): #gráfico file->mod->usrp
	def __init__(self):
		gr.top_block.__init__(self)
		self.source = gr.file_source(gr.sizeof_char, #tamanho em amostras
			"mensagem.wav", repeat=False)
		mod = blks2.qam8_mod() #Modulador QAM
		self.target = u = usrp.sink_c(0)
		#definir frequência intermediária (IF)
		res = u.tune(tx[0], #Canal DUC
					flexboard,  #placa filha (daughterboard)
					2.5e9) #Valor de IF
		self.connect(self.source, mod, self.target) #conectar blocos
if __name__ == '__main__':
	s = my_message_source()
	s.run()

