%
% Copyright 2001 Free Software Foundation, Inc.
% 
% Este arquivo faz parte do GNU Radio
% 
% O GNU Radio é um software livre; você pode redistribuí-lo e/ou modificá-lo
% it under the terms of the GNU General Public License as published by
% the Free Software Foundation; either version 2, or (at your option)
% qualquer versão posterior.
% 
% O GNU Radio é distribuído na esperança de que seja útil,
% mas SEM NENHUMA GARANTIA; sem mesmo a garantia implícita de
% MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
% GNU General Public License for more details.
% 
% You should have received a copy of the GNU General Public License
% along with GNU Radio; see the file COPYING.  If not, write to
% the Free Software Foundation, Inc., 51 Franklin Street,
% Boston, MA 02110-1301, USA.
% 

function v = read_complex_binary (filename, count)

  %% uso: read_complex_binary (filename, [count])
  %%
  %%  abre filename e retorna o conteúdo como um vetor coluna, 
  %%  tratando-os como números complexos de 32 bits
  %%

  m = nargchk (1,2,nargin);
  if (m)
    usage (m);
  end

  if (nargin < 2)
    count = Inf;
  end

  f = fopen (filename, 'rb');
  if (f < 0)
    v = 0;
    warning(['Could not open file: ' filename])
  else
    t = fread (f, [2, count], 'float');
    fclose (f);
    v = t(1,:) + t(2,:)*1i;
    [r, c] = size (v);
    v = reshape (v, c, r);
  end
